import { Injectable, NotFoundException, BadRequestException, Logger } from '@nestjs/common';
import { BookingStatus } from '@prisma/client';
import { PrismaService } from '@/config/prisma.service';
import { CreateBookingDto } from './dto/create-booking.dto';

const TIME_SLOTS = [
  '08:00-09:00', '09:00-10:00', '10:00-11:00', '11:00-12:00',
  '13:00-14:00', '14:00-15:00', '15:00-16:00', '16:00-17:00',
];

// Valid status transitions
const STATUS_TRANSITIONS: Record<BookingStatus, BookingStatus[]> = {
  pending: [BookingStatus.confirmed, BookingStatus.cancelled],
  confirmed: [BookingStatus.arriving, BookingStatus.cancelled],
  arriving: [BookingStatus.sampling, BookingStatus.cancelled],
  sampling: [BookingStatus.completed],
  completed: [],
  cancelled: [],
};

@Injectable()
export class BookingService {
  private readonly logger = new Logger(BookingService.name);

  constructor(private prisma: PrismaService) {}

  async create(userId: string, dto: CreateBookingDto) {
    // Validate package exists
    const pkg = await this.prisma.servicePackage.findUnique({ where: { id: dto.packageId } });
    if (!pkg || !pkg.isActive) throw new BadRequestException('Gói xét nghiệm không hợp lệ');

    // Validate scheduled date is not in the past
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    if (new Date(dto.scheduledDate) < today) {
      throw new BadRequestException('Không thể đặt lịch trong quá khứ');
    }

    // Validate family member belongs to user
    if (dto.familyMemberId) {
      const member = await this.prisma.familyMember.findFirst({
        where: { id: dto.familyMemberId, ownerId: userId },
      });
      if (!member) throw new BadRequestException('Thành viên gia đình không hợp lệ');
    }

    // Validate time slot
    if (!TIME_SLOTS.includes(dto.timeSlot)) {
      throw new BadRequestException('Khung giờ không hợp lệ');
    }

    // Build address snapshot
    let addressSnapshot: Record<string, unknown> = { addressLine: dto.addressLine };
    if (dto.addressId) {
      const address = await this.prisma.address.findFirst({
        where: { id: dto.addressId, userId },
      });
      if (address) {
        addressSnapshot = {
          addressLine: address.addressLine,
          province: address.province,
          district: address.district,
          ward: address.ward,
        };
      }
    }

    const booking = await this.prisma.booking.create({
      data: {
        userId,
        familyMemberId: dto.familyMemberId,
        packageId: dto.packageId,
        addressId: dto.addressId,
        addressSnapshot,
        scheduledDate: new Date(dto.scheduledDate),
        timeSlot: dto.timeSlot,
        noteForTechnician: dto.noteForTechnician,
        totalPrice: pkg.price,
      },
      include: { package: true },
    });

    // Create initial status log
    await this.prisma.bookingStatusLog.create({
      data: { bookingId: booking.id, status: BookingStatus.pending, changedBy: userId },
    });

    this.logger.log(`Booking created: ${booking.id}`);
    return booking;
  }

  async findByUser(userId: string, page = 1, limit = 10) {
    const skip = (page - 1) * limit;
    const [items, total] = await Promise.all([
      this.prisma.booking.findMany({
        where: { userId },
        include: { package: true, familyMember: true },
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
      }),
      this.prisma.booking.count({ where: { userId } }),
    ]);
    return { items, total, page, limit };
  }

  async findOne(userId: string, bookingId: string) {
    const booking = await this.prisma.booking.findFirst({
      where: { id: bookingId, userId },
      include: {
        package: { include: { tests: true } },
        familyMember: true,
        statusLogs: { orderBy: { createdAt: 'asc' } },
      },
    });
    if (!booking) throw new NotFoundException('Không tìm thấy lịch hẹn');
    return booking;
  }

  async cancel(userId: string, bookingId: string, reason?: string) {
    const booking = await this.prisma.booking.findFirst({
      where: { id: bookingId, userId },
    });
    if (!booking) throw new NotFoundException('Không tìm thấy lịch hẹn');

    this.validateTransition(booking.status, BookingStatus.cancelled);

    return this.prisma.$transaction([
      this.prisma.booking.update({
        where: { id: bookingId },
        data: { status: BookingStatus.cancelled, cancelledAt: new Date(), cancelReason: reason },
      }),
      this.prisma.bookingStatusLog.create({
        data: { bookingId, status: BookingStatus.cancelled, changedBy: userId, note: reason },
      }),
    ]);
  }

  async getAvailableSlots(date: string) {
    const bookings = await this.prisma.booking.findMany({
      where: {
        scheduledDate: new Date(date),
        status: { notIn: [BookingStatus.cancelled] },
      },
      select: { timeSlot: true },
    });
    const bookedSlots = new Set(bookings.map((b) => b.timeSlot));
    return TIME_SLOTS.filter((slot) => !bookedSlots.has(slot));
  }

  // --- Technician endpoints ---

  async findByTechnician(technicianId: string, date: string) {
    return this.prisma.booking.findMany({
      where: {
        technicianId,
        scheduledDate: new Date(date),
        status: { notIn: [BookingStatus.cancelled] },
      },
      include: { package: true, familyMember: true },
      orderBy: { timeSlot: 'asc' },
    });
  }

  async updateStatus(technicianId: string, bookingId: string, newStatus: BookingStatus, note?: string) {
    const booking = await this.prisma.booking.findFirst({
      where: { id: bookingId, technicianId },
    });
    if (!booking) throw new NotFoundException('Không tìm thấy lịch hẹn');

    this.validateTransition(booking.status, newStatus);

    return this.prisma.$transaction([
      this.prisma.booking.update({
        where: { id: bookingId },
        data: { status: newStatus },
      }),
      this.prisma.bookingStatusLog.create({
        data: { bookingId, status: newStatus, changedBy: technicianId, note },
      }),
    ]);
  }

  private validateTransition(current: BookingStatus, next: BookingStatus) {
    const allowed = STATUS_TRANSITIONS[current];
    if (!allowed.includes(next)) {
      throw new BadRequestException(
        `Không thể chuyển trạng thái từ "${current}" sang "${next}"`,
      );
    }
  }
}
