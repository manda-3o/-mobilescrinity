/* eslint-disable @typescript-eslint/no-unused-vars */
import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateTaskTagDto } from './dto/create-task-tag.dto';
import { TaskTagResponseDto } from './dto/task-tag-response.dto';
import { PrismaService } from 'src/prisma.service';
import { UpdateTaskTagDto } from './dto/update-task-tag.dto';

@Injectable()
export class TaskTagsService {
  constructor(private prisma: PrismaService) {}

  async create(dto: CreateTaskTagDto): Promise<TaskTagResponseDto> {
    const taskTag = await this.prisma.taskTag.create({
      data: {
        taskId: dto.taskId,
        tagId: dto.tagId,
      },
    });

    return taskTag;
  }

  async findAll(): Promise<TaskTagResponseDto[]> {
    const taskTags = await this.prisma.taskTag.findMany();

    return taskTags;
  }

  findOne(id: string) {
    return `This action returns a #${id} taskTag`;
  }

  update(id: string, updateTaskTagDto: UpdateTaskTagDto) {
    return `This action updates a #${id} taskTag`;
  }

  async remove(id: string) {
    const taskTag = await this.prisma.taskTag.findUnique({ where: { id } });

    if (!taskTag) {
      throw new NotFoundException('Task tag not found');
    }

    await this.prisma.taskTag.delete({ where: { id } });

    return { message: 'Task tag deleted successfully' };
  }
}
