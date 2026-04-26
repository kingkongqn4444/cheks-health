import { Controller, Get, Param } from '@nestjs/common';
import { ApiTags, ApiOperation } from '@nestjs/swagger';
import { ServicePackagesService } from './service-packages.service';

@ApiTags('Service Packages')
@Controller('service-packages')
export class ServicePackagesController {
  constructor(private service: ServicePackagesService) {}

  @Get()
  @ApiOperation({ summary: 'List all active service packages' })
  async findAll() {
    return this.service.findAll();
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get package detail with tests' })
  async findOne(@Param('id') id: string) {
    return this.service.findOne(id);
  }
}
