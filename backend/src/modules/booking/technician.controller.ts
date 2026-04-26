import { Controller, Get, Patch, Param, Query, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { BookingStatus } from '@prisma/client';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '@/common/guards/roles.guard';
import { Roles } from '@/common/decorators/roles.decorator';
import { CurrentUser } from '@/common/decorators/current-user.decorator';
import { BookingService } from './booking.service';

@ApiTags('Technician')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('technician' as any)
@Controller('technician/bookings')
export class TechnicianController {
  constructor(private bookingService: BookingService) {}

  @Get()
  @ApiOperation({ summary: 'Get technician bookings for a date' })
  async findMyBookings(
    @CurrentUser('id') techId: string,
    @Query('date') date: string,
  ) {
    return this.bookingService.findByTechnician(techId, date);
  }

  @Patch(':id/status')
  @ApiOperation({ summary: 'Update booking status' })
  async updateStatus(
    @CurrentUser('id') techId: string,
    @Param('id') bookingId: string,
    @Body('status') status: BookingStatus,
    @Body('note') note?: string,
  ) {
    return this.bookingService.updateStatus(techId, bookingId, status, note);
  }
}
