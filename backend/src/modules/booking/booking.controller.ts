import { Controller, Get, Post, Patch, Body, Param, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '@/common/decorators/current-user.decorator';
import { BookingService } from './booking.service';
import { CreateBookingDto } from './dto/create-booking.dto';

@ApiTags('Bookings')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('bookings')
export class BookingController {
  constructor(private bookingService: BookingService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new booking' })
  async create(@CurrentUser('id') userId: string, @Body() dto: CreateBookingDto) {
    return this.bookingService.create(userId, dto);
  }

  @Get()
  @ApiOperation({ summary: 'List user bookings (paginated)' })
  async findAll(
    @CurrentUser('id') userId: string,
    @Query('page') page?: number,
    @Query('limit') limit?: number,
  ) {
    return this.bookingService.findByUser(userId, page || 1, limit || 10);
  }

  @Get('available-slots')
  @ApiOperation({ summary: 'Get available time slots for a date' })
  async getAvailableSlots(@Query('date') date: string) {
    return this.bookingService.getAvailableSlots(date);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get booking detail with status log' })
  async findOne(@CurrentUser('id') userId: string, @Param('id') id: string) {
    return this.bookingService.findOne(userId, id);
  }

  @Patch(':id/cancel')
  @ApiOperation({ summary: 'Cancel a booking' })
  async cancel(
    @CurrentUser('id') userId: string,
    @Param('id') id: string,
    @Body('reason') reason?: string,
  ) {
    return this.bookingService.cancel(userId, id, reason);
  }
}
