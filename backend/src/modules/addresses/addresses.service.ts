import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '@/config/prisma.service';
import { CreateAddressDto } from './dto/create-address.dto';
import { UpdateAddressDto } from './dto/update-address.dto';

@Injectable()
export class AddressesService {
  constructor(private prisma: PrismaService) {}

  async create(userId: string, dto: CreateAddressDto) {
    if (dto.isDefault) {
      return this.prisma.$transaction([
        this.prisma.address.updateMany({ where: { userId, isDefault: true }, data: { isDefault: false } }),
        this.prisma.address.create({ data: { userId, ...dto } }),
      ]).then(([, created]) => created);
    }
    return this.prisma.address.create({ data: { userId, ...dto } });
  }

  async findAllByUser(userId: string) {
    return this.prisma.address.findMany({
      where: { userId },
      orderBy: [{ isDefault: 'desc' }, { createdAt: 'desc' }],
    });
  }

  async update(userId: string, addressId: string, dto: UpdateAddressDto) {
    const address = await this.prisma.address.findFirst({
      where: { id: addressId, userId },
    });
    if (!address) throw new NotFoundException('Địa chỉ không tồn tại');

    if (dto.isDefault) {
      return this.prisma.$transaction([
        this.prisma.address.updateMany({ where: { userId, isDefault: true }, data: { isDefault: false } }),
        this.prisma.address.update({ where: { id: addressId }, data: dto }),
      ]).then(([, updated]) => updated);
    }
    return this.prisma.address.update({ where: { id: addressId }, data: dto });
  }

  async remove(userId: string, addressId: string) {
    const address = await this.prisma.address.findFirst({
      where: { id: addressId, userId },
    });
    if (!address) throw new NotFoundException('Địa chỉ không tồn tại');
    await this.prisma.address.delete({ where: { id: addressId } });
    return { message: 'Đã xóa địa chỉ' };
  }
}
