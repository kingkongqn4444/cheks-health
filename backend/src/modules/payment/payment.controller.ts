import { Controller, Post, Body, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '@/common/decorators/current-user.decorator';
import { PaymentService } from './payment.service';

@ApiTags('Payments')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('payments')
export class PaymentController {
  constructor(private paymentService: PaymentService) {}

  @Post('vietqr')
  @ApiOperation({ summary: 'Create VietQR payment' })
  async createVietQR(
    @CurrentUser('id') userId: string,
    @Body('bookingId') bookingId: string,
  ) {
    return this.paymentService.createVietQR(userId, bookingId);
  }

  @Post('momo')
  @ApiOperation({ summary: 'Create MoMo payment' })
  async createMomo(
    @CurrentUser('id') userId: string,
    @Body('bookingId') bookingId: string,
  ) {
    return this.paymentService.createMomo(userId, bookingId);
  }

  @Post('cod')
  @ApiOperation({ summary: 'Create COD payment' })
  async createCOD(
    @CurrentUser('id') userId: string,
    @Body('bookingId') bookingId: string,
  ) {
    return this.paymentService.createCOD(userId, bookingId);
  }
}
