import { Module } from '@nestjs/common';
import { BookingController } from './booking.controller';
import { BookingService } from './booking.service';
import { TechnicianController } from './technician.controller';

@Module({
  controllers: [BookingController, TechnicianController],
  providers: [BookingService],
  exports: [BookingService],
})
export class BookingModule {}
