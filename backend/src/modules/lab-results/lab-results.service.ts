import { Injectable, NotFoundException, Logger } from '@nestjs/common';
import { LabResultStatus } from '@prisma/client';
import { PrismaService } from '@/config/prisma.service';
import { ResultAnalysisService } from './result-analysis.service';

@Injectable()
export class LabResultsService {
  private readonly logger = new Logger(LabResultsService.name);

  constructor(
    private prisma: PrismaService,
    private analysisService: ResultAnalysisService,
  ) {}

  async upload(technicianId: string, bookingId: string, data: {
    fileUrl: string;
    fileType?: string;
    fileSizeBytes?: number;
    parsedValues?: Record<string, number>;
  }) {
    const result = await this.prisma.labResult.create({
      data: {
        bookingId,
        uploadedBy: technicianId,
        fileUrl: data.fileUrl,
        fileType: data.fileType,
        fileSizeBytes: data.fileSizeBytes,
        parsedValues: data.parsedValues as any,
      },
    });

    // Auto-analyze if parsed values provided
    if (data.parsedValues && Object.keys(data.parsedValues).length > 0) {
      const analysis = await this.analysisService.analyze(data.parsedValues);
      await this.prisma.labResult.update({
        where: { id: result.id },
        data: { analysis: analysis as any, status: LabResultStatus.analyzed },
      });
      this.logger.log(`Lab result analyzed: ${result.id}`);
    }

    return result;
  }

  async findByBooking(bookingId: string) {
    return this.prisma.labResult.findMany({
      where: { bookingId },
      orderBy: { createdAt: 'desc' },
    });
  }

  async findByUser(userId: string, page = 1, limit = 10) {
    const skip = (page - 1) * limit;
    // Get bookings for user, then their results
    const bookings = await this.prisma.booking.findMany({
      where: { userId },
      select: { id: true },
    });
    const bookingIds = bookings.map((b) => b.id);

    const [items, total] = await Promise.all([
      this.prisma.labResult.findMany({
        where: { bookingId: { in: bookingIds } },
        orderBy: { createdAt: 'desc' },
        skip,
        take: limit,
      }),
      this.prisma.labResult.count({
        where: { bookingId: { in: bookingIds } },
      }),
    ]);

    return { items, total, page, limit };
  }
}
