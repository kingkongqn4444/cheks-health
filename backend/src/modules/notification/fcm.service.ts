import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '@/config/prisma.service';
import { FirebaseConfig } from '@/config/firebase.config';

@Injectable()
export class FcmService {
  private readonly logger = new Logger(FcmService.name);

  constructor(
    private prisma: PrismaService,
    private firebase: FirebaseConfig,
  ) {}

  async registerDevice(userId: string, fcmToken: string, platform?: string) {
    await this.prisma.device.upsert({
      where: { fcmToken },
      update: { userId, platform, isActive: true, lastUsedAt: new Date() },
      create: { userId, fcmToken, platform },
    });
  }

  async sendToUser(userId: string, title: string, body: string, data?: Record<string, string>) {
    const devices = await this.prisma.device.findMany({
      where: { userId, isActive: true },
      select: { fcmToken: true },
    });

    if (devices.length === 0) return;

    const tokens = devices.map((d) => d.fcmToken);

    try {
      const result = await this.firebase.messaging.sendEachForMulticast({
        tokens,
        notification: { title, body },
        data,
        android: { priority: 'high' },
        apns: { payload: { aps: { sound: 'default', badge: 1 } } },
      });

      // Deactivate failed tokens
      const failedTokens = result.responses
        .map((r, i) => (!r.success ? tokens[i] : null))
        .filter(Boolean) as string[];

      if (failedTokens.length > 0) {
        await this.prisma.device.updateMany({
          where: { fcmToken: { in: failedTokens } },
          data: { isActive: false },
        });
      }

      this.logger.log(`FCM sent to ${userId}: ${result.successCount}/${tokens.length} success`);
    } catch (error) {
      this.logger.error(`FCM error for ${userId}: ${error}`);
    }
  }
}
