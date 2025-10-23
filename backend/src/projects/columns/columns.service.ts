import { Injectable, NotFoundException } from '@nestjs/common';
import { CreateColumnDto } from './dto/create-column.dto';
import { UpdateColumnDto } from './dto/update-column.dto';
import { PrismaService } from 'src/prisma.service';
import { ColumnResponseDto } from './dto/column-response.dto';
import { ProjectsService } from '../projects.service';

@Injectable()
export class ColumnsService {

  constructor(private prisma: PrismaService, private projectsService: ProjectsService){}

  async create(dto: CreateColumnDto): Promise<ColumnResponseDto> {
    const column = await this.prisma.column.create({
      data: {
        ...dto
      }
    })


    return column;
  }
  
  async findAll(userId: string): Promise<ColumnResponseDto[]> {
    // Étape 1 : récupérer tous les projets de l'utilisateur
    const projects = await this.projectsService.findAll(userId);

    if (projects.length === 0) {
      return [];
    }

    const columns: ColumnResponseDto[] = [];

    // Étape 2 : pour chaque projet, récupérer ses colonnes
    for (let i = 0; i < projects.length; i++) {
      const cols = await this.prisma.column.findMany({
        where: { projectId: projects[i].id },
      });

      cols.forEach((col) => columns.push(col));
    }

    return columns;
  }


  async findOne(id: string) {
    return `This action returns a #${id} column`;
  }

  async update(id: string, dto: UpdateColumnDto): Promise<ColumnResponseDto> {
    const column  = await this.prisma.column.findUnique({where: {id}})
    
    if(!column){
      throw new NotFoundException("Column doesn't exist")
    }

    const updated = await this.prisma.column.update({
      where: {id},
      data: {
        ...dto
      }
    })

    return updated;
  }

  async remove(id: string): Promise<any> {
    const column  = await this.prisma.column.findUnique({where: {id}})
    
    if(!column){
      throw new NotFoundException("Column doesn't exist")
    }

    await this.prisma.column.delete({where: {id}})

    return {message: "Column deleted successfully"};
  }

  async removeAllTasks(columnId: string): Promise<any> {
    // Vérifier si la colonne existe
    const column = await this.prisma.column.findUnique({
      where: { id: columnId },
    });

    if (!column) {
      throw new NotFoundException("Column doesn't exist");
    }

    // Supprimer toutes les tâches associées à cette colonne
    await this.prisma.task.deleteMany({
      where: { columnId },
    });

    return { message: "All tasks deleted successfully from the column" };
  }


}
