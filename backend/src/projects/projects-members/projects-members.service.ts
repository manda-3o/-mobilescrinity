import { Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from 'src/prisma.service';
import { CreateProjectsMemberDto } from './dto/create-projects-member.dto';
import { UpdateProjectsMemberDto } from './dto/update-projects-member.dto';

@Injectable()
export class ProjectsMembersService {
  constructor(private prisma: PrismaService) {}

  async create(dto: any , projectId: string ) {
    await this.prisma.projectMember.create({
      data: {
        role: dto.role,
        userId: dto.userId,
        projectId: projectId
      }
    });
    return { message: "Project member added successfully" };
  }

  async findAll(projectId: string) {
    const members = await this.prisma.projectMember.findMany({
      where: { projectId },
      include: { user: true }
    });

    const formattedMembers = await Promise.all(
      members.map(async member => {
        const user = await this.prisma.user.findUnique({
          where: { id: member.userId }
        });

        return {
          ...member,
          externalId: user?.externalId || "",
          userEmail: user?.email || "Unknown user",
          userName: user?.username || "Unknown user",
          avatarUrl: user?.avatarUrl || "img.example.com"
        };
      })
    );

    return formattedMembers;
  }

  async findOne(id: string) {
    const member = await this.prisma.projectMember.findUnique({ where: { id } });
    if (!member) throw new NotFoundException("Project member not found");
    return member;
  }

  async update(id: string, dto: UpdateProjectsMemberDto) {
    const member = await this.prisma.projectMember.findUnique({ where: { id } });
    if (!member) throw new NotFoundException("Project member not found");

    const updated = await this.prisma.projectMember.update({
      where: { id },
      data: { ...dto }
    });

    return updated;
  }

  async remove(id: string) {
    const member = await this.prisma.projectMember.findUnique({ where: { id } });
    if (!member) throw new NotFoundException("Project member not found");

    await this.prisma.projectMember.delete({ where: { id } });
    return { message: "Project member deleted successfully" };
  }
}
