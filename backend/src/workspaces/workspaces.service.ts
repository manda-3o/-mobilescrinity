import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateWorkspaceDto } from './dto/create-workspace.dto';
import { UpdateWorkspaceDto } from './dto/update-workspace.dto';
import { WorkspaceResponseDto } from './dto/response-workspace.dto';
import { PrismaService } from 'src/prisma.service';

@Injectable()
export class WorkspacesService {
  constructor(private prisma: PrismaService){}

  async create(dto: CreateWorkspaceDto, user): Promise<WorkspaceResponseDto> {
    let workspace: WorkspaceResponseDto = await this.prisma.workspace.create({
      data:{
        name: dto.name,
      }
    })

    const member = await this.prisma.workspaceMember.create({
      data: {
        role: "OWNER",
        userId: user.id,
        workspaceId: workspace.id,
      }
    })

    workspace.userRole = 'OWNER'
    return workspace;
  }

  async findAll(userId): Promise<WorkspaceResponseDto[]> {
    const workspaceMembers = await this.prisma.workspaceMember.findMany({
      where: { userId }
    });

    if (workspaceMembers.length === 0) return [];
    const workspaces = await Promise.all(
      workspaceMembers.map(async (wm) => {
        const ws: WorkspaceResponseDto | null = await this.prisma.workspace.findUnique({
          where: { id: wm.workspaceId }
        });
        ws && (ws.userRole = wm.role)
        return ws
      })
    );

    return workspaces.filter(ws => ws !== null);
  }


  async findOne(id: string): Promise<WorkspaceResponseDto> {
    const workspace = await this.prisma.workspace.findUnique({
      where: {
        id: id
      }
    })

    if (!workspace) {
      throw new NotFoundException('Workspace not found'); // ou autre traitement
    }  

    return workspace;
  }

  async update(id: string, dto: UpdateWorkspaceDto): Promise<WorkspaceResponseDto> {
    const workspace = await this.prisma.workspace.findUnique({where:{id}})
    
    if (!workspace) {
      throw new NotFoundException('Workspace not found'); // ou autre traitement
    }  

    const updated = await this.prisma.workspace.update({where: {id:id}, data: {
      ...dto
    }})

    return updated;
  }

  async remove(id: string) {
    const workspace = await this.prisma.workspace.findUnique({
      where: {id}
    })

    
    if (!workspace) {
      throw new NotFoundException('Workspace not found'); // ou autre traitement
    }  

    await this.prisma.workspace.delete({where: {id}})

    return { message: 'Workspace deleted successfully' };
  }
}
