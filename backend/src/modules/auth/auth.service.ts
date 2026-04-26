import {
  Injectable,
  Inject,
  UnauthorizedException,
  ConflictException,
  Logger,
} from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import { ConfigService } from '@nestjs/config';
import Redis from 'ioredis';
import { PrismaService } from '@/config/prisma.service';
import { REDIS_CLIENT } from '@/config/redis.module';
import { FirebaseConfig } from '@/config/firebase.config';
import { RegisterDto } from './dto/register.dto';

const REFRESH_BLACKLIST_PREFIX = 'rt_blacklist:';

@Injectable()
export class AuthService {
  private readonly logger = new Logger(AuthService.name);

  constructor(
    private prisma: PrismaService,
    private jwt: JwtService,
    private config: ConfigService,
    private firebase: FirebaseConfig,
    @Inject(REDIS_CLIENT) private redis: Redis,
  ) {}

  async verifyFirebaseToken(idToken: string) {
    try {
      return await this.firebase.auth.verifyIdToken(idToken);
    } catch {
      throw new UnauthorizedException('Invalid Firebase token');
    }
  }

  async register(dto: RegisterDto) {
    const decoded = await this.verifyFirebaseToken(dto.firebaseToken);

    const existing = await this.prisma.user.findFirst({
      where: {
        OR: [
          { firebaseUid: decoded.uid },
          { phone: decoded.phone_number || dto.phone },
        ],
      },
    });
    if (existing) throw new ConflictException('User already exists');

    const user = await this.prisma.user.create({
      data: {
        firebaseUid: decoded.uid,
        phone: decoded.phone_number || dto.phone,
        fullName: dto.fullName,
        dateOfBirth: dto.dateOfBirth ? new Date(dto.dateOfBirth) : null,
        gender: dto.gender,
        province: dto.province,
        district: dto.district,
        email: dto.email,
      },
    });

    this.logger.log(`User registered: ${user.id}`);
    return this.generateTokens(user.id, user.role);
  }

  async login(firebaseToken: string) {
    const decoded = await this.verifyFirebaseToken(firebaseToken);

    const user = await this.prisma.user.findUnique({
      where: { firebaseUid: decoded.uid },
    });
    if (!user || !user.isActive) {
      throw new UnauthorizedException('User not found or deactivated');
    }

    return this.generateTokens(user.id, user.role);
  }

  async refreshToken(refreshToken: string) {
    try {
      const payload = this.jwt.verify(refreshToken, {
        secret: this.config.get('JWT_SECRET'),
      });
      if (payload.type !== 'refresh') {
        throw new UnauthorizedException('Invalid refresh token');
      }

      // Check if token is blacklisted (already used)
      const jti = `${payload.sub}:${payload.iat}`;
      const isBlacklisted = await this.redis.get(`${REFRESH_BLACKLIST_PREFIX}${jti}`);
      if (isBlacklisted) {
        throw new UnauthorizedException('Refresh token already used');
      }

      // Blacklist the old token (TTL = remaining token lifetime)
      const ttl = payload.exp - Math.floor(Date.now() / 1000);
      if (ttl > 0) {
        await this.redis.setex(`${REFRESH_BLACKLIST_PREFIX}${jti}`, ttl, '1');
      }

      return this.generateTokens(payload.sub, payload.role);
    } catch (err) {
      if (err instanceof UnauthorizedException) throw err;
      throw new UnauthorizedException('Invalid or expired refresh token');
    }
  }

  private generateTokens(userId: string, role: string) {
    const accessToken = this.jwt.sign(
      { sub: userId, role, type: 'access' },
      { expiresIn: this.config.get('JWT_ACCESS_EXPIRY', '15m') },
    );
    const refreshToken = this.jwt.sign(
      { sub: userId, role, type: 'refresh' },
      { expiresIn: this.config.get('JWT_REFRESH_EXPIRY', '7d') },
    );
    return { accessToken, refreshToken, userId };
  }
}
