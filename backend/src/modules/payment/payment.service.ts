import { Injectable, NotFoundException, BadRequestException, Logger } from '@nestjs/common';
import { PaymentMethod, PaymentStatus, BookingStatus } from '@prisma/client';
import { PrismaService } from '@/config/prisma.service';
import { SepayProvider } from './providers/sepay.provider';
import { MomoProvider } from './providers/momo.provider';

@Injectable()
export class PaymentService {
  private readonly logger = new Logger(PaymentService.name);

  constructor(
    private prisma: PrismaService,
    private sepay: SepayProvider,
    private momo: MomoProvider,
  ) {}

  async createVietQR(userId: string, bookingId: string) {
    const booking = await this.validateBookingForPayment(userId, bookingId);
    const payment = await this.prisma.payment.create({
      data: {
        bookingId,
        method: PaymentMethod.vietqr,
        amount: booking.totalPrice,
        status: PaymentStatus.pending,
      },
    });

    const qrData = await this.sepay.createQR({
      amount: Number(booking.totalPrice),
      orderCode: payment.id,
      description: `Cheks - ${payment.id.slice(0, 8)}`,
    });

    return { paymentId: payment.id, ...qrData };
  }

  async createMomo(userId: string, bookingId: string) {
    const booking = await this.validateBookingForPayment(userId, bookingId);
    const payment = await this.prisma.payment.create({
      data: {
        bookingId,
        method: PaymentMethod.momo,
        amount: booking.totalPrice,
        status: PaymentStatus.pending,
      },
    });

    const momoData = await this.momo.createPayment({
      amount: Number(booking.totalPrice),
      orderId: payment.id,
      orderInfo: `Thanh toán Cheks #${payment.id.slice(0, 8)}`,
    });

    return { paymentId: payment.id, ...momoData };
  }

  async createCOD(userId: string, bookingId: string) {
    const booking = await this.validateBookingForPayment(userId, bookingId);
    const payment = await this.prisma.payment.create({
      data: {
        bookingId,
        method: PaymentMethod.cod,
        amount: booking.totalPrice,
        status: PaymentStatus.pending,
      },
    });
    return { paymentId: payment.id, method: 'cod' };
  }

  async handleSepayWebhook(data: { transactionRef: string; amount: number; status: string }) {
    return this.confirmPayment(data.transactionRef, data.amount, PaymentMethod.vietqr, data);
  }

  async handleMomoCallback(data: { orderId: string; resultCode: number; amount: number }) {
    const status = data.resultCode === 0 ? 'success' : 'failed';
    return this.confirmPayment(data.orderId, data.amount, PaymentMethod.momo, { ...data, status });
  }

  async collectCOD(technicianId: string, bookingId: string) {
    const booking = await this.prisma.booking.findFirst({
      where: { id: bookingId, technicianId },
    });
    if (!booking) throw new NotFoundException('Booking not found');

    const payment = await this.prisma.payment.findFirst({
      where: { bookingId, method: PaymentMethod.cod, status: PaymentStatus.pending },
    });
    if (!payment) throw new BadRequestException('No COD payment found');

    await this.prisma.payment.update({
      where: { id: payment.id },
      data: { status: PaymentStatus.completed, paidAt: new Date() },
    });

    this.logger.log(`COD collected: booking=${bookingId}`);
    return { message: 'Đã thu tiền' };
  }

  private async validateBookingForPayment(userId: string, bookingId: string) {
    const booking = await this.prisma.booking.findFirst({
      where: { id: bookingId, userId },
    });
    if (!booking) throw new NotFoundException('Không tìm thấy lịch hẹn');

    const existingPayment = await this.prisma.payment.findFirst({
      where: { bookingId, status: PaymentStatus.completed },
    });
    if (existingPayment) throw new BadRequestException('Đã thanh toán rồi');

    return booking;
  }

  private async confirmPayment(
    paymentIdOrRef: string,
    amount: number,
    method: PaymentMethod,
    providerData: Record<string, unknown>,
  ) {
    // Find payment by ID (MoMo orderId) or transaction ref (SePay)
    const payment = await this.prisma.payment.findFirst({
      where: method === PaymentMethod.momo
        ? { id: paymentIdOrRef, method }
        : { transactionRef: paymentIdOrRef, method },
    });

    // Idempotent: already completed
    if (!payment) {
      // For SePay, try matching by ID as fallback
      const byId = await this.prisma.payment.findFirst({
        where: { id: paymentIdOrRef, method, status: PaymentStatus.pending },
      });
      if (!byId) {
        this.logger.warn(`Payment not found: ${paymentIdOrRef}`);
        return;
      }
      return this.completePayment(byId.id, byId.bookingId, amount, paymentIdOrRef, providerData);
    }

    if (payment.status === PaymentStatus.completed) return;

    return this.completePayment(payment.id, payment.bookingId, amount, paymentIdOrRef, providerData);
  }

  private async completePayment(
    paymentId: string,
    bookingId: string,
    amount: number,
    transactionRef: string,
    providerData: Record<string, unknown>,
  ) {
    await this.prisma.$transaction([
      this.prisma.payment.update({
        where: { id: paymentId },
        data: {
          status: PaymentStatus.completed,
          transactionRef,
          providerData: providerData as any,
          paidAt: new Date(),
        },
      }),
      this.prisma.booking.update({
        where: { id: bookingId },
        data: { status: BookingStatus.confirmed },
      }),
    ]);

    this.logger.log(`Payment confirmed: ${paymentId}, booking: ${bookingId}`);
  }
}
