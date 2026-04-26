import { Controller, Get, Post, Body, Query, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '@/common/decorators/current-user.decorator';
import { HealthMetricsService } from './health-metrics.service';
import { CreateHealthMetricDto } from './dto/create-health-metric.dto';
import { QueryHealthMetricsDto } from './dto/query-health-metrics.dto';

@ApiTags('Health Metrics')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('health-metrics')
export class HealthMetricsController {
  constructor(private healthMetricsService: HealthMetricsService) {}

  @Post()
  @ApiOperation({ summary: 'Record a new health metric' })
  async create(
    @CurrentUser('id') userId: string,
    @Body() dto: CreateHealthMetricDto,
  ) {
    return this.healthMetricsService.create(userId, dto);
  }

  @Get()
  @ApiOperation({ summary: 'Query health metrics with filters' })
  async findAll(
    @CurrentUser('id') userId: string,
    @Query() query: QueryHealthMetricsDto,
  ) {
    return this.healthMetricsService.findByUser(userId, query);
  }

  @Get('latest')
  @ApiOperation({ summary: 'Get latest value for each metric type' })
  async getLatest(@CurrentUser('id') userId: string) {
    return this.healthMetricsService.getLatestByUser(userId);
  }
}
