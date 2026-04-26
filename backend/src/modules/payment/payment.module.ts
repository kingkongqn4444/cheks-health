import { Module } from '@nestjs/common';
import { PaymentController } from './payment.controller';
import { WebhookController } from './webhook.controller';
import { PaymentService } from './payment.service';
import { SepayProvider } from './providers/sepay.provider';
import { MomoProvider } from './providers/momo.provider';

@Module({
  controllers: [PaymentController, WebhookController],
  providers: [PaymentService, SepayProvider, MomoProvider],
  exports: [PaymentService],
})
export class PaymentModule {}
