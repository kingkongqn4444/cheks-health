import { Module } from '@nestjs/common';
import { HealthMetricsController } from './health-metrics.controller';
import { HealthMetricsService } from './health-metrics.service';
import { EvaluationService } from './evaluation.service';

@Module({
  controllers: [HealthMetricsController],
  providers: [HealthMetricsService, EvaluationService],
  exports: [HealthMetricsService],
})
export class HealthMetricsModule {}
