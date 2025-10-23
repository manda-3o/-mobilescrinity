import { Body, Injectable, NotFoundException, UnauthorizedException } from '@nestjs/common';
import { CreateProjectDto } from './dto/create-project.dto';
import { UpdateProjectDto } from './dto/update-project.dto';
import { Prisma, PrismaClient, Project } from 'generated/prisma';
import { PrismaService } from 'src/prisma.service';
import { ResponseProjectDto } from './dto/project-reponse.dto';
import { CreateProjectMemberDto } from './dto/create-project-member.dto';
import { MemberResponseDto } from './dto/member-response.dto';
import { Workspace } from 'src/workspaces/entities/workspace.entity';
import { UpdateMemberDto } from './dto/update-member.dto';

@Injectable()
export class ProjectsService {
  constructor(private prisma: PrismaService){}

  private toResponseDto(project: Project): ResponseProjectDto {

    return {
      id: project.id,
      title: project.title,
      content: project.content,
      createdAt: project.createdAt.toISOString(),
      startDate: project.startDate?.toISOString(),
      dueDate: project.dueDate?.toISOString(),
      isArchived: project.isArchived,
      workspaceId: project.workspaceId,
      type: project.type,
      parentId: project.parentId
    }
  }

  async create(dto: CreateProjectDto, userId: string): Promise<ResponseProjectDto> {

    if(dto.workspaceId) {
      const workspaceMember = await this.prisma.workspaceMember.findUnique({
        where: {
           userId_workspaceId: {
            userId: userId,
            workspaceId: dto.workspaceId
          }
        }
      })

      if(!workspaceMember || workspaceMember.role == "VIEWER"){
        throw new UnauthorizedException("You are not allowed to create a project in this workspace")
      }
      
    }

    const project =  await this.prisma.project.create({
      data: {
        title: dto.title,
        content: dto.content,
        startDate: dto.startDate ? new Date(dto.startDate) : null,
        dueDate: dto.dueDate ? new Date(dto.dueDate) : null,
        workspaceId: dto.workspaceId ?? null
      }
    })

    const column = await this.prisma.column.create({
      data: {
        name: "Recourses",
        projectId: project.id,
        position: 1
      }
    })

    const member = await this.prisma.projectMember.create({
      data: {
        projectId: project.id,
        role: 'ADMIN',
        userId: userId
      }
    })
  
    return this.toResponseDto(project)
  }

  async findAll(userId): Promise<any> {
    const members = await this.prisma.projectMember.findMany({
      where: {
        userId
      }
    })

    if(members.length == 0) {
      return []
    }

    
    const projects = await Promise.all(
      members.map(async (pm) => {
        const p = await this.prisma.project.findUnique({
          where: { id: pm.projectId }
        });

        const result = {...p, userRole: pm.role}

        return result
      })
    );

    return projects.filter(p => p !== null);
  }

  async findOne(id: string): Promise<ResponseProjectDto> {
    const project = await this.prisma.project.findUnique({
      where: {
        id: id
      }
    })
    
    if (!project) {
      throw new NotFoundException('Projet non trouvé');
    }

    return this.toResponseDto(project);
  }

  async update(id: string, dto: UpdateProjectDto): Promise<ResponseProjectDto> {
    const project = await this.prisma.project.findUnique({where: {id: id}});

    console.log("Found project", project)

    if (!project) {
      throw new NotFoundException('Projet non trouvé');
    }

    const updated = await this.prisma.project.update({
      where: {id:id},
      data:{
        isArchived: dto.isArchived,
        title: dto.title,
        content: dto.content,
        startDate: dto.startDate ? new Date(dto.startDate) :null,
        dueDate: dto.dueDate ? new Date(dto.dueDate) : null
      }
    })

    return this.toResponseDto(updated)

  }

  async remove(id: string): Promise<any>  {
    const project = await this.prisma.project.findUnique({
      where: {
        id: id
      }
    })

    if (!project) {
      throw new NotFoundException('Projet non trouvé'); // ou autre traitement
    }  
    
    await this.prisma.project.delete({where:{id}})
    

    return { message: 'Projet supprimé avec succès' };
  }
 
  async createProjectMember(dto: CreateProjectMemberDto): Promise<MemberResponseDto>{
    const member = await this.prisma.projectMember.create({
      data: {
        ...dto
      }
    })

    return member;
  }

  async updateProjectMember(id: string,dto: UpdateMemberDto): Promise<MemberResponseDto> {
    const member = await this.prisma.projectMember.findUnique({where:{id}})

    if(!member) {
      throw new NotFoundException("Member not found")
    }

    const updated  = await this.prisma.projectMember.update({
      where: {id},
      data: {
        ...dto
      }
    })

    return updated
  }

  async deleteProjectMember(id: string): Promise<any> {
    const member = await this.prisma.projectMember.findUnique({where:{id}})
    
    if(!member) {
      throw new NotFoundException("Member not found")
    }

    await this.prisma.projectMember.delete({where: {id}})
    
    return {message: "Member deleted successfully"}
  }

  async findMembers(projectId: string): Promise<MemberResponseDto[]>{
    const project = await this.prisma.project.findUnique({where:{id: projectId}})

    if(!project){
      throw new NotFoundException("The project does not exist") 
    }

    //Here's a condition to verify if the 
    //user is a member of the project

    const members = await this.prisma.projectMember.findMany({where: {projectId}})

    return members

  } 

}
