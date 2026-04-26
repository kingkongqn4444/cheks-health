import { Controller, Get, Post, Body, Param, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '@/common/guards/roles.guard';
import { Roles } from '@/common/decorators/roles.decorator';
import { CurrentUser } from '@/common/decorators/current-user.decorator';
import { LabResultsService } from './lab-results.service';

@ApiTags('Lab Results')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller()
export class LabResultsController {
  constructor(private service: LabResultsService) {}

  @Post('technician/bookings/:bookingId/results')
  @UseGuards(RolesGuard)
  @Roles('technician' as any)
  @ApiOperation({ summary: 'Upload lab result (technician)' })
  async upload(
    @CurrentUser('id') techId: string,
    @Param('bookingId') bookingId: string,
    @Body() body: { fileUrl: string; fileType?: string; fileSizeBytes?: number; parsedValues?: Record<string, number> },
  ) {
    return this.service.upload(techId, bookingId, body);
  }

  @Get('lab-results/booking/:bookingId')
  @ApiOperation({ summary: 'Get lab results for a booking' })
  async findByBooking(@Param('bookingId') bookingId: string) {
    return this.service.findByBooking(bookingId);
  }

  @Get('lab-results/me')
  @ApiOperation({ summary: 'Get all my lab results' })
  async findMine(
    @CurrentUser('id') userId: string,
    @Query('page') page?: number,
    @Query('limit') limit?: number,
  ) {
    return this.service.findByUser(userId, page || 1, limit || 10);
  }
}
