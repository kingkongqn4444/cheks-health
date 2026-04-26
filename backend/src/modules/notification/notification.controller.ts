import { Controller, Get, Post, Patch, Body, Param, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '@/common/decorators/current-user.decorator';
import { NotificationService } from './notification.service';
import { FcmService } from './fcm.service';

@ApiTags('Notifications')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('notifications')
export class NotificationController {
  constructor(
    private notificationService: NotificationService,
    private fcmService: FcmService,
  ) {}

  @Get()
  @ApiOperation({ summary: 'List notifications (paginated)' })
  async findAll(
    @CurrentUser('id') userId: string,
    @Query('page') page?: number,
    @Query('limit') limit?: number,
  ) {
    return this.notificationService.findByUser(userId, page || 1, limit || 20);
  }

  @Patch(':id/read')
  @ApiOperation({ summary: 'Mark notification as read' })
  async markAsRead(@CurrentUser('id') userId: string, @Param('id') id: string) {
    return this.notificationService.markAsRead(userId, id);
  }

  @Patch('read-all')
  @ApiOperation({ summary: 'Mark all notifications as read' })
  async markAllRead(@CurrentUser('id') userId: string) {
    return this.notificationService.markAllRead(userId);
  }

  @Post('devices')
  @ApiOperation({ summary: 'Register FCM device token' })
  async registerDevice(
    @CurrentUser('id') userId: string,
    @Body('fcmToken') fcmToken: string,
    @Body('platform') platform?: string,
  ) {
    await this.fcmService.registerDevice(userId, fcmToken, platform);
    return { message: 'Device registered' };
  }
}
