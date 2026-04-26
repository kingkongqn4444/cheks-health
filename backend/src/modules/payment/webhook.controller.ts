import { Controller, Post, Body, Logger, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiTags, ApiOperation } from '@nestjs/swagger';
import { PaymentService } from './payment.service';

@ApiTags('Webhooks')
@Controller('webhooks')
export class WebhookController {
  private readonly logger = new Logger(WebhookController.name);

  constructor(private paymentService: PaymentService) {}

  @Post('sepay')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'SePay VietQR webhook' })
  async sepayWebhook(@Body() body: any) {
    // TODO: Verify HMAC signature from SePay headers
    this.logger.log(`SePay webhook: ${JSON.stringify(body)}`);

    try {
      await this.paymentService.handleSepayWebhook({
        transactionRef: body.content || body.orderCode,
        amount: body.transferAmount || body.amount,
        status: body.status || 'success',
      });
    } catch (e) {
      this.logger.error(`SePay webhook error: ${e}`);
    }

    return { success: true };
  }

  @Post('momo')
  @HttpCode(HttpStatus.OK)
  @ApiOperation({ summary: 'MoMo IPN callback' })
  async momoCallback(@Body() body: any) {
    // TODO: Verify HMAC signature from MoMo
    this.logger.log(`MoMo callback: resultCode=${body.resultCode}`);

    try {
      await this.paymentService.handleMomoCallback({
        orderId: body.orderId,
        resultCode: body.resultCode,
        amount: body.amount,
      });
    } catch (e) {
      this.logger.error(`MoMo callback error: ${e}`);
    }

    return { resultCode: 0 };
  }
}
