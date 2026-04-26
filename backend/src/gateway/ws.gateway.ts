import {
  WebSocketGateway,
  WebSocketServer,
  OnGatewayConnection,
  OnGatewayDisconnect,
  SubscribeMessage,
  ConnectedSocket,
  MessageBody,
} from '@nestjs/websockets';
import { Logger } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { Server, Socket } from 'socket.io';

@WebSocketGateway({
  cors: { origin: '*', credentials: true },
  namespace: '/ws',
})
export class WsGateway implements OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer() server: Server;
  private readonly logger = new Logger(WsGateway.name);

  constructor(private jwt: JwtService) {}

  async handleConnection(client: Socket) {
    try {
      const token = client.handshake.auth?.token || client.handshake.headers?.authorization?.split(' ')[1];
      if (!token) throw new Error('No token');

      const payload = this.jwt.verify(token);
      if (payload.type !== 'access') throw new Error('Invalid token type');

      // Join personal room
      client.data.userId = payload.sub;
      client.join(`user:${payload.sub}`);
      this.logger.log(`Client connected: ${payload.sub}`);
    } catch {
      client.disconnect();
    }
  }

  handleDisconnect(client: Socket) {
    if (client.data.userId) {
      this.logger.log(`Client disconnected: ${client.data.userId}`);
    }
  }

  @SubscribeMessage('booking:subscribe')
  handleBookingSubscribe(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { bookingId: string },
  ) {
    client.join(`booking:${data.bookingId}`);
  }

  @SubscribeMessage('booking:unsubscribe')
  handleBookingUnsubscribe(
    @ConnectedSocket() client: Socket,
    @MessageBody() data: { bookingId: string },
  ) {
    client.leave(`booking:${data.bookingId}`);
  }

  // --- Emit methods called by services ---

  emitBookingStatusChanged(bookingId: string, userId: string, status: string) {
    const payload = { bookingId, status, timestamp: new Date().toISOString() };
    this.server.to(`booking:${bookingId}`).emit('booking:status_changed', payload);
    this.server.to(`user:${userId}`).emit('booking:status_changed', payload);
  }

  emitPaymentConfirmed(bookingId: string, userId: string, paymentId: string) {
    const payload = { bookingId, paymentId, timestamp: new Date().toISOString() };
    this.server.to(`user:${userId}`).emit('payment:confirmed', payload);
  }

  emitNewNotification(userId: string, notification: Record<string, unknown>) {
    this.server.to(`user:${userId}`).emit('notification:new', notification);
  }
}
