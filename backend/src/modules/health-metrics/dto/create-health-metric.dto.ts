import { IsString, IsObject, IsOptional, IsArray, IsDateString, MaxLength } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateHealthMetricDto {
  @ApiProperty({
    example: 'blood_pressure',
    description: 'blood_pressure | heart_rate | blood_glucose | bmi | cholesterol | temperature',
  })
  @IsString()
  @MaxLength(30)
  metricType: string;

  @ApiProperty({
    example: { systolic: 120, diastolic: 80 },
    description: 'Metric values as JSON. Single: {"value": 72}. Compound: {"systolic": 120, "diastolic": 80}',
  })
  @IsObject()
  value: Record<string, number>;

  @ApiPropertyOptional({ example: 'Đo sau khi ăn sáng' })
  @IsOptional()
  @IsString()
  note?: string;

  @ApiPropertyOptional({ example: ['exercise', 'fasting'] })
  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  tags?: string[];

  @ApiPropertyOptional({ description: 'ISO date string. Defaults to now.' })
  @IsOptional()
  @IsDateString()
  measuredAt?: string;
}
