import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateTagDto } from './dto/create-tag.dto';
import { UpdateTagDto } from './dto/update-tag.dto';
import { PrismaService } from 'src/prisma.service';
import { TagResponseDto } from './dto/tag-reponse.dto';

@Injectable()
export class TagsService {
  constructor(private prisma: PrismaService) {}

  async create(dto: CreateTagDto): Promise<TagResponseDto> {
    const tag = await this.prisma.tag.create({
      data: {
        name: dto.name,
        color: dto.color,
        projectId: dto.projectId,
      },
    });

    return tag;
  }

  async findAll(): Promise<TagResponseDto[]> {
    const tags = await this.prisma.tag.findMany();

    return tags;
  }

  findOne(id: string) {
    return `This action returns a #${id} tag`;
  }

  async update(id: string, dto: UpdateTagDto): Promise<TagResponseDto> {
    const tag = await this.prisma.tag.findUnique({
      where: {
        id,
      },
    });

    if (!tag) {
      throw new NotFoundException('Tag not found');
    }

    const updated = await this.prisma.tag.update({
      where: { id },
      data: {
        ...dto,
      },
    });

    return updated;
  }

  async remove(id: string) {
    const tag = await this.prisma.tag.findUnique({
      where: {
        id,
      },
    });

    if (!tag) {
      throw new NotFoundException('Tag not found');
    }
    await this.prisma.tag.delete({ where: { id } });
    return { message: 'Tag deleted successfully' };
  }
}
