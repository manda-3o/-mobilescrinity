import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateMemberDto } from './dto/create-member.dto';
import { UpdateMemberDto } from './dto/update-member.dto';
import { PrismaService } from 'src/prisma.service';

@Injectable()
export class MembersService {
  constructor(private prisma: PrismaService){}

  async create(dto: any) {
    const members = await this.prisma.workspaceMember.create({
      data: {
        role: dto.role,
        userId: dto.userId,
        workspaceId: dto.workspaceId
      }
    })

    return 'This action adds a new member';
  }

  async findAll(workspaceId: string) {  
    const members = await this.prisma.workspaceMember.findMany({
      where: { workspaceId },
      include: {
        user: true
      }
    });

    const newMembers = await Promise.all(
      members.map(async member => {
        const user = await this.prisma.user.findUnique({
          where: { id: member.userId },
        });

        return {
          ...member,
          externalId: user?.externalId || "",
          userEmail: user?.email || "Unknown user",
          userName: user?.username || "Unknown user",
          avatarUrl: user?.avatarUrl || "img.exemple.com"
        };
      })
    );

    return newMembers;
  }


  findOne(id: number) {
    return `This action returns a #${id} member`;
  }

  async update(id: string, updateMemberDto: UpdateMemberDto) {
    const member = await this.prisma.workspaceMember.findUnique({
      where: {
        id: id
      }
    })

    if(!member){
      throw new NotFoundException("Member not found")
    }

    const updated = await this.prisma.workspaceMember.update({
      where: {id: id},
      data: {
        ...updateMemberDto
      }
    })

    return updated;
  }

  async remove(id: string) {
    const member = await this.prisma.workspaceMember.findUnique({where: {id}})

    if(!member){
      throw new NotFoundException("Member not found")
    }

    await this.prisma.workspaceMember.delete({where: {id}})
    return {message: "Member deleted successfully"};
  }
}
