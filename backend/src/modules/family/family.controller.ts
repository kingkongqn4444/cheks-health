import { Controller, Get, Post, Patch, Delete, Body, Param, UseGuards } from '@nestjs/common';
import { ApiTags, ApiBearerAuth, ApiOperation } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { CurrentUser } from '@/common/decorators/current-user.decorator';
import { FamilyService } from './family.service';
import { CreateFamilyMemberDto } from './dto/create-family-member.dto';
import { UpdateFamilyMemberDto } from './dto/update-family-member.dto';

@ApiTags('Family Members')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('family-members')
export class FamilyController {
  constructor(private familyService: FamilyService) {}

  @Post()
  @ApiOperation({ summary: 'Add family member (max 10)' })
  async create(@CurrentUser('id') userId: string, @Body() dto: CreateFamilyMemberDto) {
    return this.familyService.create(userId, dto);
  }

  @Get()
  @ApiOperation({ summary: 'List all family members' })
  async findAll(@CurrentUser('id') userId: string) {
    return this.familyService.findAllByOwner(userId);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get family member by ID' })
  async findOne(@CurrentUser('id') userId: string, @Param('id') memberId: string) {
    return this.familyService.findOne(userId, memberId);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update family member' })
  async update(
    @CurrentUser('id') userId: string,
    @Param('id') memberId: string,
    @Body() dto: UpdateFamilyMemberDto,
  ) {
    return this.familyService.update(userId, memberId, dto);
  }

  @Delete(':id')
  @ApiOperation({ summary: 'Remove family member' })
  async remove(@CurrentUser('id') userId: string, @Param('id') memberId: string) {
    return this.familyService.remove(userId, memberId);
  }
}
