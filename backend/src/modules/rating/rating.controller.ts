import { Controller, Post, Body, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '@/common/decorators/current-user.decorator';
import { RatingService } from './rating.service';

@ApiTags('Ratings')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('ratings')
export class RatingController {
  constructor(private service: RatingService) {}

  @Post()
  @ApiOperation({ summary: 'Rate a completed booking' })
  async create(
    @CurrentUser('id') userId: string,
    @Body() body: { bookingId: string; score: number; comment?: string },
  ) {
    return this.service.create(userId, body.bookingId, body.score, body.comment);
  }
}
