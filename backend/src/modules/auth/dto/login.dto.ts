import { IsString } from 'class-validator';
import { ApiProperty } from '@nestjs/swagger';

export class LoginDto {
  @ApiProperty({ description: 'Firebase ID token from phone auth' })
  @IsString()
  firebaseToken: string;
}
