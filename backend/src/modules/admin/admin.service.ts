import { Injectable } from '@nestjs/common';
import { BookingStatus } from '@prisma/client';
import { PrismaService } from '@/config/prisma.service';

@Injectable()
export class AdminService {
  constructor(private prisma: PrismaService) {}

  async getDashboardStats() {
    const today = new Date();
    today.setHours(0, 0, 0, 0);
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);

    const [totalUsers, todayBookings, activeBookings, completedBookings] = await Promise.all([
      this.prisma.user.count({ where: { isActive: true, role: 'patient' } }),
      this.prisma.booking.count({
        where: { scheduledDate: { gte: today, lt: tomorrow } },
      }),
      this.prisma.booking.count({
        where: { status: { in: [BookingStatus.confirmed, BookingStatus.arriving, BookingStatus.sampling] } },
      }),
      this.prisma.booking.count({ where: { status: BookingStatus.completed } }),
    ]);

    return { totalUsers, todayBookings, activeBookings, completedBookings };
  }

  async getUsers(page = 1, limit = 20, search?: string) {
    const where = search ? {
      OR: [
        { fullName: { contains: search, mode: 'insensitive' as const } },
        { phone: { contains: search } },
      ],
    } : {};

    const [items, total] = await Promise.all([
      this.prisma.user.findMany({
        where,
        select: { id: true, phone: true, fullName: true, role: true, isActive: true, createdAt: true },
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.user.count({ where }),
    ]);

    return { items, total, page, limit };
  }

  async getBookings(page = 1, limit = 20, status?: BookingStatus) {
    const where = status ? { status } : {};
    const [items, total] = await Promise.all([
      this.prisma.booking.findMany({
        where,
        include: { package: true, familyMember: true },
        orderBy: { createdAt: 'desc' },
        skip: (page - 1) * limit,
        take: limit,
      }),
      this.prisma.booking.count({ where }),
    ]);
    return { items, total, page, limit };
  }

  async getTechnicians() {
    return this.prisma.user.findMany({
      where: { role: 'technician' },
      select: {
        id: true,
        fullName: true,
        phone: true,
        isActive: true,
      },
    });
  }
}
