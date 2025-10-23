import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from 'src/prisma.service';
import { CreateTaskMemberDto } from './dto/create-task-member.dto';
import { UpdateTaskMemberDto } from './dto/update-task-member.dto';
import { RoleTask } from 'generated/prisma';

@Injectable()
export class TaskMembersService {
  constructor(private prisma: PrismaService) {}

  async create(dto: any, user) {
    console.log("DTO for assignees :", dto)
    const taskMember = await this.prisma.taskMember.create({
      data: {
        role: dto.role,
        userId: dto.userId,
        taskId: dto.taskId,
        avatarUrl: dto.avatarUrl
      },
      include: {user: true}
    });

    return {...taskMember};
  }

  async findAll(taskId: string) {
    const members = await this.prisma.taskMember.findMany({
      where: { taskId },
      include: {
        user: true,
      },
    });

    return members.map((member) => ({
      ...member,
      userEmail: member.user?.email || 'Unknown user',
      userName: member.user?.username || 'Unknown user',
    }));
  }

  async update(id: string, dto: UpdateTaskMemberDto) {
    const member = await this.prisma.taskMember.findUnique({ where: { id } });

    if (!member) throw new NotFoundException('Task member not found');

    return this.prisma.taskMember.update({
      where: { id },
      data: dto,
    });
  }

  async remove(id: string) {
    const member = await this.prisma.taskMember.findUnique({ where: { id } });

    if (!member) throw new NotFoundException('Task member not found');

    await this.prisma.taskMember.delete({ where: { id } });

    return { message: 'Task member deleted successfully' };
  }
}
