import { Controller, Get, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { BookingStatus } from '@prisma/client';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { RolesGuard } from '@/common/guards/roles.guard';
import { Roles } from '@/common/decorators/roles.decorator';
import { AdminService } from './admin.service';

@ApiTags('Admin')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('admin' as any)
@Controller('admin')
export class AdminController {
  constructor(private service: AdminService) {}

  @Get('dashboard')
  @ApiOperation({ summary: 'Admin dashboard stats' })
  async getDashboard() {
    return this.service.getDashboardStats();
  }

  @Get('users')
  @ApiOperation({ summary: 'List users (paginated, searchable)' })
  async getUsers(
    @Query('page') page?: number,
    @Query('limit') limit?: number,
    @Query('search') search?: string,
  ) {
    return this.service.getUsers(page || 1, limit || 20, search);
  }

  @Get('bookings')
  @ApiOperation({ summary: 'List bookings with filters' })
  async getBookings(
    @Query('page') page?: number,
    @Query('limit') limit?: number,
    @Query('status') status?: BookingStatus,
  ) {
    return this.service.getBookings(page || 1, limit || 20, status);
  }

  @Get('technicians')
  @ApiOperation({ summary: 'List technicians' })
  async getTechnicians() {
    return this.service.getTechnicians();
  }
}
