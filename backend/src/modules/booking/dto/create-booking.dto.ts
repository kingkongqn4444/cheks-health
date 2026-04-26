import { IsString, IsOptional, IsDateString, MaxLength, IsUUID } from 'class-validator';
import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';

export class CreateBookingDto {
  @ApiProperty({ description: 'Service package ID' })
  @IsUUID()
  packageId: string;

  @ApiPropertyOptional({ description: 'Family member ID (null = self)' })
  @IsOptional()
  @IsUUID()
  familyMemberId?: string;

  @ApiPropertyOptional({ description: 'Saved address ID' })
  @IsOptional()
  @IsUUID()
  addressId?: string;

  @ApiPropertyOptional({ description: 'Address line if no saved address' })
  @IsOptional()
  @IsString()
  addressLine?: string;

  @ApiProperty({ example: '2026-05-15' })
  @IsDateString()
  scheduledDate: string;

  @ApiProperty({ example: '09:00-10:00' })
  @IsString()
  @MaxLength(20)
  timeSlot: string;

  @ApiPropertyOptional({ example: 'Vui lòng gọi trước 15 phút' })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  noteForTechnician?: string;
}
