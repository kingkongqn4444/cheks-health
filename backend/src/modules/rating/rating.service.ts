import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { BookingStatus } from '@prisma/client';
import { PrismaService } from '@/config/prisma.service';

@Injectable()
export class RatingService {
  constructor(private prisma: PrismaService) {}

  async create(userId: string, bookingId: string, score: number, comment?: string) {
    if (score < 1 || score > 5) throw new BadRequestException('Điểm đánh giá từ 1-5');

    const booking = await this.prisma.booking.findFirst({
      where: { id: bookingId, userId, status: BookingStatus.completed },
    });
    if (!booking) throw new NotFoundException('Lịch hẹn chưa hoàn thành');
    if (!booking.technicianId) throw new BadRequestException('Chưa có kỹ thuật viên');

    const existing = await this.prisma.rating.findUnique({ where: { bookingId } });
    if (existing) throw new BadRequestException('Đã đánh giá rồi');

    const rating = await this.prisma.rating.create({
      data: { bookingId, userId, technicianId: booking.technicianId, score, comment },
    });

    // Update technician average rating
    const { _avg, _count } = await this.prisma.rating.aggregate({
      where: { technicianId: booking.technicianId },
      _avg: { score: true },
      _count: { score: true },
    });

    await this.prisma.technicianProfile.upsert({
      where: { userId: booking.technicianId },
      update: {
        averageRating: _avg.score || 0,
        totalRatings: _count.score || 0,
      },
      create: {
        userId: booking.technicianId,
        averageRating: _avg.score || 0,
        totalRatings: _count.score || 0,
      },
    });

    return rating;
  }
}
