import {
  Injectable,
  NotFoundException,
  ConflictException,
} from '@nestjs/common';
import { CreateUserDto } from './dto/create-user.dto';
import { PrismaService } from '../prisma.service';
import { UserResponseDto } from './dto/user-response.dto';
import { Prisma } from '@prisma/client';
@Injectable()
export class UsersService {
  constructor(private prisma: PrismaService) {}

  async syncUser(dto: CreateUserDto): Promise<UserResponseDto> {
    const user = this.prisma.user.upsert({
      where: {externalId: dto.externalId},
      update: {
        email: dto.email,
        username: dto.username,
        avatarUrl: dto.avatarUrl
      },
      create: {
        ...dto
      }
    })
    try {
      const user = await this.prisma.user.upsert({
        where: { externalId: dto.externalId },
        update: {
          externalId: dto.externalId,
          email: dto.email,
          username: dto.username,
          avatarUrl: dto.avatarUrl,
        },
        create: {
          externalId: dto.externalId,
          email: dto.email,
          username: dto.username,
          avatarUrl: dto.avatarUrl,
        },
      });

      return user;
    } catch (error) {
      if (error) {
        if (error.code === 'P2002') {
          throw new ConflictException(
            `User with email '${dto.email}' already exists.`,
          );
        }
      }
      throw error;
    }
  }

  async search(query: string): Promise<UserResponseDto[]> {
    const users = await this.prisma.user.findMany({where: {
      OR: [
        {
          username: {
            contains: query,
            mode: 'insensitive',
          },
        },
        {
          email: {
            contains: query,
            mode: 'insensitive',
          },
        },
      ]
    }})
    return users
  }

  async findAll(): Promise<UserResponseDto[]>{
    const users = await this.prisma.user.findMany()

    return users;
  }

  async remove(externalId: string) {
    const user = await this.prisma.user.findUnique({ where: { externalId } });

    if (!user) {
      throw new NotFoundException('User does not exist');
    }

    await this.prisma.user.delete({ where: { externalId } });

    return { message: 'User deleted successfully' };
  }
}
  