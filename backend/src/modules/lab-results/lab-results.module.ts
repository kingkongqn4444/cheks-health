import { Module } from '@nestjs/common';
import { LabResultsController } from './lab-results.controller';
import { LabResultsService } from './lab-results.service';
import { ResultAnalysisService } from './result-analysis.service';

@Module({
  controllers: [LabResultsController],
  providers: [LabResultsService, ResultAnalysisService],
  exports: [LabResultsService],
})
export class LabResultsModule {}
