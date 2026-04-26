import { Injectable, Logger } from '@nestjs/common';
import { MetricEvaluation } from '@prisma/client';
import { PrismaService } from '@/config/prisma.service';

interface EvaluationResult {
  overall: MetricEvaluation;
  details: Record<string, { value: number; evaluation: MetricEvaluation; description: string }>;
}

@Injectable()
export class EvaluationService {
  private readonly logger = new Logger(EvaluationService.name);

  constructor(private prisma: PrismaService) {}

  async evaluate(metricType: string, value: Record<string, unknown>): Promise<EvaluationResult> {
    const thresholds = await this.prisma.metricThreshold.findMany({
      where: { metricType, isActive: true },
    });

    if (thresholds.length === 0) {
      return { overall: MetricEvaluation.good, details: {} };
    }

    const details: EvaluationResult['details'] = {};
    let worstEval: MetricEvaluation = MetricEvaluation.good;

    for (const threshold of thresholds) {
      const numValue = Number(value[threshold.field]);
      if (isNaN(numValue)) continue;

      const evaluation = this.evaluateValue(numValue, {
        goodMin: threshold.goodMin ? Number(threshold.goodMin) : null,
        goodMax: threshold.goodMax ? Number(threshold.goodMax) : null,
        warningMin: threshold.warningMin ? Number(threshold.warningMin) : null,
        warningMax: threshold.warningMax ? Number(threshold.warningMax) : null,
        dangerMin: threshold.dangerMin ? Number(threshold.dangerMin) : null,
        dangerMax: threshold.dangerMax ? Number(threshold.dangerMax) : null,
      });

      details[threshold.field] = {
        value: numValue,
        evaluation,
        description: threshold.descriptionVi || threshold.field,
      };

      // Track worst evaluation
      if (evaluation === MetricEvaluation.danger) {
        worstEval = MetricEvaluation.danger;
      } else if (evaluation === MetricEvaluation.warning && worstEval !== MetricEvaluation.danger) {
        worstEval = MetricEvaluation.warning;
      }
    }

    return { overall: worstEval, details };
  }

  private evaluateValue(
    value: number,
    t: {
      goodMin: number | null;
      goodMax: number | null;
      warningMin: number | null;
      warningMax: number | null;
      dangerMin: number | null;
      dangerMax: number | null;
    },
  ): MetricEvaluation {
    // Check danger first (both too high and too low)
    if (t.dangerMax !== null && value >= t.dangerMax) return MetricEvaluation.danger;
    if (t.dangerMin !== null && value < t.dangerMin) return MetricEvaluation.danger;

    // Check good range
    if (t.goodMin !== null && t.goodMax !== null) {
      if (value >= t.goodMin && value <= t.goodMax) return MetricEvaluation.good;
    }

    // Check warning range (values between good and danger)
    if (t.warningMin !== null && value >= t.warningMin) return MetricEvaluation.warning;
    if (t.warningMax !== null && value <= t.warningMax) return MetricEvaluation.warning;

    // Outside known ranges = danger
    return MetricEvaluation.danger;
  }
}
