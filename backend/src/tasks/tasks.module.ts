import { Module } from '@nestjs/common';
import { TasksService } from './tasks.service';
import { TasksController } from './tasks.controller';
import { PrismaModule } from '../prisma.module';
import { TaskMembersModule } from './task-member/task-member.module';
import { ProjectsModule } from 'src/projects/projects.module';

@Module({
  imports: [PrismaModule, ProjectsModule, TaskMembersModule],
  controllers: [TasksController],
  providers: [TasksService],
})
export class TasksModule {}
