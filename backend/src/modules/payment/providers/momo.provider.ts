import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as crypto from 'crypto';

interface CreatePaymentParams {
  amount: number;
  orderId: string;
  orderInfo: string;
}

@Injectable()
export class MomoProvider {
  private readonly logger = new Logger(MomoProvider.name);
  private readonly partnerCode: string;
  private readonly accessKey: string;
  private readonly secretKey: string;
  private readonly endpoint: string;
  private readonly redirectUrl: string;
  private readonly ipnUrl: string;

  constructor(private config: ConfigService) {
    this.partnerCode = config.get('MOMO_PARTNER_CODE', '');
    this.accessKey = config.get('MOMO_ACCESS_KEY', '');
    this.secretKey = config.get('MOMO_SECRET_KEY', '');
    this.endpoint = config.get('MOMO_ENDPOINT', 'https://test-payment.momo.vn/v2/gateway/api/create');
    this.redirectUrl = config.get('MOMO_REDIRECT_URL', '');
    this.ipnUrl = config.get('MOMO_IPN_URL', '');
  }

  async createPayment(params: CreatePaymentParams) {
    const requestId = params.orderId;
    const extraData = '';

    // Generate HMAC SHA256 signature per MoMo docs
    const rawSignature = `accessKey=${this.accessKey}&amount=${params.amount}&extraData=${extraData}&ipnUrl=${this.ipnUrl}&orderId=${params.orderId}&orderInfo=${params.orderInfo}&partnerCode=${this.partnerCode}&redirectUrl=${this.redirectUrl}&requestId=${requestId}&requestType=payWithMethod`;
    const signature = crypto.createHmac('sha256', this.secretKey).update(rawSignature).digest('hex');

    const body = {
      partnerCode: this.partnerCode,
      requestId,
      amount: params.amount,
      orderId: params.orderId,
      orderInfo: params.orderInfo,
      redirectUrl: this.redirectUrl,
      ipnUrl: this.ipnUrl,
      requestType: 'payWithMethod',
      extraData,
      lang: 'vi',
      signature,
    };

    try {
      const response = await fetch(this.endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
      });
      const data = await response.json() as Record<string, unknown>;

      this.logger.log(`MoMo payment created: ${params.orderId}`);
      return {
        payUrl: data.payUrl as string,
        deeplink: data.deeplink as string | undefined,
        qrCodeUrl: data.qrCodeUrl as string | undefined,
      };
    } catch (error) {
      this.logger.error(`MoMo API error: ${error}`);
      throw error;
    }
  }
}
