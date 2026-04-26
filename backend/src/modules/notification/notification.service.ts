import { Injectable } from '@nestjs/common';
import { NotificationType } from '@prisma/client';
import { PrismaService } from '@/config/prisma.service';
import { FcmService } from './fcm.service';
import { WsGateway } from '@/gateway/ws.gateway';

@Injectable()
export class NotificationService {
  constructor(
    private prisma: PrismaService,
    private fcm: FcmService,
    private ws: WsGateway,
  ) {}

  async create(params: {
    userId: string;
    type: NotificationType;
    titleVi: string;
    bodyVi: string;
    data?: Record<string, unknown>;
  }) {
    // Store in DB via raw SQL (partitioned table)
    const id = crypto.randomUUID();
    await this.prisma.$executeRaw`
      INSERT INTO notifications (id, user_id, type, title_vi, body_vi, data, created_at)
      VALUES (${id}::uuid, ${params.userId}::uuid, ${params.type}::"NotificationType",
              ${params.titleVi}, ${params.bodyVi}, ${JSON.stringify(params.data || {})}::jsonb, NOW())
    `;

    const notification = { id, ...params, isRead: false, createdAt: new Date() };

    // Push via WebSocket (real-time)
    this.ws.emitNewNotification(params.userId, notification);

    // Push via FCM (background)
    await this.fcm.sendToUser(params.userId, params.titleVi, params.bodyVi, {
      type: params.type,
      ...(params.data as Record<string, string> || {}),
    });

    return notification;
  }

  async findByUser(userId: string, page = 1, limit = 20) {
    const offset = (page - 1) * limit;
    const items = await this.prisma.notification.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: limit,
      skip: offset,
    });
    const unreadCount = await this.prisma.notification.count({
      where: { userId, isRead: false },
    });
    return { items, unreadCount, page, limit };
  }

  async markAsRead(userId: string, notificationId: string) {
    await this.prisma.$executeRaw`
      UPDATE notifications SET is_read = true
      WHERE id = ${notificationId}::uuid AND user_id = ${userId}::uuid
    `;
    return { message: 'Đã đọc' };
  }

  async markAllRead(userId: string) {
    await this.prisma.$executeRaw`
      UPDATE notifications SET is_read = true WHERE user_id = ${userId}::uuid AND is_read = false
    `;
    return { message: 'Đã đọc tất cả' };
  }

  // --- Convenience methods for booking events ---

  async notifyBookingStatus(userId: string, bookingId: string, status: string) {
    const templates: Record<string, { title: string; body: string }> = {
      confirmed: { title: 'Lịch hẹn đã xác nhận', body: 'Lịch hẹn xét nghiệm của bạn đã được xác nhận.' },
      arriving: { title: 'Kỹ thuật viên đang đến', body: 'Kỹ thuật viên đang di chuyển đến địa chỉ của bạn.' },
      sampling: { title: 'Đang lấy mẫu', body: 'Kỹ thuật viên đang tiến hành lấy mẫu.' },
      completed: { title: 'Dịch vụ hoàn thành', body: 'Dịch vụ xét nghiệm đã hoàn thành. Cảm ơn bạn!' },
      cancelled: { title: 'Lịch hẹn đã hủy', body: 'Lịch hẹn xét nghiệm đã bị hủy.' },
    };

    const tmpl = templates[status];
    if (!tmpl) return;

    return this.create({
      userId,
      type: NotificationType.booking_status,
      titleVi: tmpl.title,
      bodyVi: tmpl.body,
      data: { bookingId, status },
    });
  }

  async notifyPaymentConfirmed(userId: string, bookingId: string) {
    return this.create({
      userId,
      type: NotificationType.booking_status,
      titleVi: 'Thanh toán thành công',
      bodyVi: 'Thanh toán cho lịch hẹn xét nghiệm đã được xác nhận.',
      data: { bookingId },
    });
  }
}
