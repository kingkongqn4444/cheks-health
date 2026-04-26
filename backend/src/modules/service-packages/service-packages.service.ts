import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '@/config/prisma.service';

@Injectable()
export class ServicePackagesService {
  constructor(private prisma: PrismaService) {}

  async findAll() {
    return this.prisma.servicePackage.findMany({
      where: { isActive: true },
      include: { tests: { orderBy: { sortOrder: 'asc' } } },
      orderBy: { sortOrder: 'asc' },
    });
  }

  async findOne(id: string) {
    const pkg = await this.prisma.servicePackage.findUnique({
      where: { id },
      include: { tests: { orderBy: { sortOrder: 'asc' } } },
    });
    if (!pkg || !pkg.isActive) throw new NotFoundException('Gói xét nghiệm không tồn tại');
    return pkg;
  }
}
