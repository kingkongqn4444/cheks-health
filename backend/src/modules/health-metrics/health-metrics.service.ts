import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '@/config/prisma.service';
import { EvaluationService } from './evaluation.service';
import { CreateHealthMetricDto } from './dto/create-health-metric.dto';
import { QueryHealthMetricsDto } from './dto/query-health-metrics.dto';

@Injectable()
export class HealthMetricsService {
  private readonly logger = new Logger(HealthMetricsService.name);

  constructor(
    private prisma: PrismaService,
    private evaluationService: EvaluationService,
  ) {}

  async create(userId: string, dto: CreateHealthMetricDto) {
    const evalResult = await this.evaluationService.evaluate(
      dto.metricType,
      dto.value as Record<string, unknown>,
    );

    // Prisma doesn't natively support partitioned tables well for inserts,
    // so we use raw SQL for the partitioned health_metrics table
    const id = crypto.randomUUID();
    const measuredAt = dto.measuredAt ? new Date(dto.measuredAt) : new Date();

    await this.prisma.$executeRaw`
      INSERT INTO health_metrics (id, user_id, metric_type, value, evaluation, note, tags, measured_at, created_at)
      VALUES (
        ${id}::uuid,
        ${userId}::uuid,
        ${dto.metricType},
        ${JSON.stringify(dto.value)}::jsonb,
        ${evalResult.overall}::"MetricEvaluation",
        ${dto.note || null},
        ${dto.tags || []},
        ${measuredAt},
        NOW()
      )
    `;

    return {
      id,
      userId,
      metricType: dto.metricType,
      value: dto.value,
      evaluation: evalResult.overall,
      evaluationDetails: evalResult.details,
      note: dto.note,
      tags: dto.tags || [],
      measuredAt,
    };
  }

  async findByUser(userId: string, query: QueryHealthMetricsDto) {
    const where: any = { userId };

    if (query.metricType) where.metricType = query.metricType;
    if (query.from || query.to) {
      where.measuredAt = {};
      if (query.from) where.measuredAt.gte = new Date(query.from);
      if (query.to) where.measuredAt.lte = new Date(query.to);
    }
    if (query.tags?.length) {
      where.tags = { hasSome: query.tags };
    }

    const [items, total] = await Promise.all([
      this.prisma.healthMetric.findMany({
        where,
        orderBy: { measuredAt: 'desc' },
        take: query.limit || 20,
        skip: query.offset || 0,
      }),
      this.prisma.healthMetric.count({ where }),
    ]);

    return { items, total, limit: query.limit || 20, offset: query.offset || 0 };
  }

  async getLatestByUser(userId: string) {
    // Get the latest metric for each type
    const metricTypes = [
      'blood_pressure', 'heart_rate', 'blood_glucose',
      'bmi', 'cholesterol', 'temperature',
    ];

    const latest = await Promise.all(
      metricTypes.map(async (type) => {
        const metric = await this.prisma.healthMetric.findFirst({
          where: { userId, metricType: type },
          orderBy: { measuredAt: 'desc' },
        });
        return metric;
      }),
    );

    return latest.filter(Boolean);
  }
}
