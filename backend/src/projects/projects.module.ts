import { Module } from '@nestjs/common';
import { ProjectsService } from './projects.service';
import { ProjectsController } from './projects.controller';
import { PrismaModule } from '../prisma.module';
import { ColumnsModule } from './columns/columns.module';
import { ProjectsMembersModule } from './projects-members/projects-members.module';

@Module({
  imports: [PrismaModule, ProjectsMembersModule],
  controllers: [ProjectsController],
  providers: [ProjectsService],
  exports: [ProjectsService],
})
export class ProjectsModule {}
