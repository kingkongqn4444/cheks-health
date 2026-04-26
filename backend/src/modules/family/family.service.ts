import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '@/config/prisma.service';
import { CreateFamilyMemberDto } from './dto/create-family-member.dto';
import { UpdateFamilyMemberDto } from './dto/update-family-member.dto';

const MAX_FAMILY_MEMBERS = 10;

@Injectable()
export class FamilyService {
  constructor(private prisma: PrismaService) {}

  async create(ownerId: string, dto: CreateFamilyMemberDto) {
    const count = await this.prisma.familyMember.count({ where: { ownerId } });
    if (count >= MAX_FAMILY_MEMBERS) {
      throw new BadRequestException(`Tối đa ${MAX_FAMILY_MEMBERS} thành viên gia đình`);
    }

    return this.prisma.familyMember.create({
      data: {
        ownerId,
        fullName: dto.fullName,
        relationship: dto.relationship,
        dateOfBirth: dto.dateOfBirth ? new Date(dto.dateOfBirth) : null,
        gender: dto.gender,
        heightCm: dto.heightCm,
        weightKg: dto.weightKg,
        medicalConditions: dto.medicalConditions || [],
        allergies: dto.allergies || [],
        medications: dto.medications || [],
      },
    });
  }

  async findAllByOwner(ownerId: string) {
    return this.prisma.familyMember.findMany({
      where: { ownerId },
      orderBy: { createdAt: 'asc' },
    });
  }

  async findOne(ownerId: string, memberId: string) {
    const member = await this.prisma.familyMember.findFirst({
      where: { id: memberId, ownerId },
    });
    if (!member) throw new NotFoundException('Không tìm thấy thành viên');
    return member;
  }

  async update(ownerId: string, memberId: string, dto: UpdateFamilyMemberDto) {
    await this.findOne(ownerId, memberId);
    return this.prisma.familyMember.update({
      where: { id: memberId },
      data: {
        ...(dto.fullName && { fullName: dto.fullName }),
        ...(dto.relationship !== undefined && { relationship: dto.relationship }),
        ...(dto.dateOfBirth !== undefined && { dateOfBirth: dto.dateOfBirth ? new Date(dto.dateOfBirth) : null }),
        ...(dto.gender !== undefined && { gender: dto.gender }),
        ...(dto.heightCm !== undefined && { heightCm: dto.heightCm }),
        ...(dto.weightKg !== undefined && { weightKg: dto.weightKg }),
        ...(dto.medicalConditions !== undefined && { medicalConditions: dto.medicalConditions }),
        ...(dto.allergies !== undefined && { allergies: dto.allergies }),
        ...(dto.medications !== undefined && { medications: dto.medications }),
      },
    });
  }

  async remove(ownerId: string, memberId: string) {
    await this.findOne(ownerId, memberId);
    await this.prisma.familyMember.delete({ where: { id: memberId } });
    return { message: 'Đã xóa thành viên' };
  }
}
