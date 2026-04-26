import { IsString, IsOptional, IsArray, IsDateString, IsInt, Min, Max } from 'class-validator';
import { ApiPropertyOptional } from '@nestjs/swagger';
import { Type } from 'class-transformer';

export class QueryHealthMetricsDto {
  @ApiPropertyOptional({ example: 'blood_pressure' })
  @IsOptional()
  @IsString()
  metricType?: string;

  @ApiPropertyOptional({ description: 'ISO date string for range start' })
  @IsOptional()
  @IsDateString()
  from?: string;

  @ApiPropertyOptional({ description: 'ISO date string for range end' })
  @IsOptional()
  @IsDateString()
  to?: string;

  @ApiPropertyOptional({ example: ['exercise', 'fasting'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  tags?: string[];

  @ApiPropertyOptional({ default: 20 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(100)
  limit?: number;

  @ApiPropertyOptional({ default: 0 })
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(0)
  offset?: number;
}
