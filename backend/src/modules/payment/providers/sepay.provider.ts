import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

interface CreateQRParams {
  amount: number;
  orderCode: string;
  description: string;
}

@Injectable()
export class SepayProvider {
  private readonly logger = new Logger(SepayProvider.name);
  private readonly bankId: string;
  private readonly accountNo: string;

  constructor(private config: ConfigService) {
    this.bankId = config.get('SEPAY_BANK_ID', 'MB');
    this.accountNo = config.get('SEPAY_ACCOUNT_NO', '');
  }

  async createQR(params: CreateQRParams) {
    // SePay VietQR uses a standard URL format for QR generation
    // The actual payment verification happens via webhook
    const qrUrl = `https://qr.sepay.vn/img?bank=${this.bankId}&acc=${this.accountNo}&template=compact&amount=${params.amount}&des=${encodeURIComponent(params.description)}`;

    this.logger.log(`VietQR created: ${params.orderCode}, amount: ${params.amount}`);

    return {
      qrCodeUrl: qrUrl,
      bankId: this.bankId,
      accountNo: this.accountNo,
      amount: params.amount,
      description: params.description,
    };
  }
}
