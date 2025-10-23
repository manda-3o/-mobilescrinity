import { Module } from '@nestjs/common';
import { TaskMembersService } from './task-member.service';
import { TaskMembersController } from './task-member.controller';
import { PrismaModule } from 'src/prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [TaskMembersController],
  providers: [TaskMembersService],
})
export class TaskMembersModule {}
