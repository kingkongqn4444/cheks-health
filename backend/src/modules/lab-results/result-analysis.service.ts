import { Injectable } from '@nestjs/common';
import { PrismaService } from '@/config/prisma.service';

interface AnalysisResult {
  summaryVi: string;
  recommendationsVi: string[];
  flags: string[];
}

@Injectable()
export class ResultAnalysisService {
  constructor(private prisma: PrismaService) {}

  async analyze(parsedValues: Record<string, number>): Promise<AnalysisResult> {
    const thresholds = await this.prisma.metricThreshold.findMany({
      where: { isActive: true },
    });

    const recommendations: string[] = [];
    const flags: string[] = [];
    let dangerCount = 0;
    let warningCount = 0;

    for (const [key, value] of Object.entries(parsedValues)) {
      const threshold = thresholds.find(
        (t) => t.metricType === key || `${t.metricType}.${t.field}` === key,
      );
      if (!threshold) continue;

      const goodMax = threshold.goodMax ? Number(threshold.goodMax) : null;
      const dangerMax = threshold.dangerMax ? Number(threshold.dangerMax) : null;

      if (dangerMax && value >= dangerMax) {
        dangerCount++;
        flags.push(key);
        recommendations.push(
          `Chỉ số ${threshold.descriptionVi || key} ở mức nguy hiểm (${value}). Cần khám bác sĩ ngay.`,
        );
      } else if (goodMax && value > goodMax) {
        warningCount++;
        recommendations.push(
          `Chỉ số ${threshold.descriptionVi || key} cần theo dõi thêm (${value}). Nên kiểm tra lại sau 2 tuần.`,
        );
      } else {
        recommendations.push(
          `Chỉ số ${threshold.descriptionVi || key} bình thường (${value}).`,
        );
      }
    }

    let summaryVi: string;
    if (dangerCount > 0) {
      summaryVi = `Có ${dangerCount} chỉ số ở mức nguy hiểm. Cần khám thêm.`;
    } else if (warningCount > 0) {
      summaryVi = `Có ${warningCount} chỉ số cần theo dõi. Nhìn chung ổn.`;
    } else {
      summaryVi = 'Tất cả chỉ số trong phạm vi bình thường.';
    }

    return { summaryVi, recommendationsVi: recommendations, flags };
  }
}
