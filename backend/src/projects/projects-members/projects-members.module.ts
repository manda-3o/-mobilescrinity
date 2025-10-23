import { Module } from '@nestjs/common';
import { ProjectsMembersService } from './projects-members.service';
import { ProjectsMembersController } from './projects-members.controller';
import { PrismaModule } from '../../prisma.module';

@Module({
  imports: [PrismaModule],
  controllers: [ProjectsMembersController],
  providers: [ProjectsMembersService],
})
export class ProjectsMembersModule {}
