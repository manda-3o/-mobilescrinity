import { Module } from '@nestjs/common';
import { WorkspacesService } from './workspaces.service';
import { WorkspacesController } from './workspaces.controller';
import { PrismaModule } from '../prisma.module';
import { MembersController } from './members/members.controller';
import { MembersModule } from './members/members.module';
import { MembersService } from './members/members.service';

@Module({
  imports: [PrismaModule, MembersModule],
  controllers: [WorkspacesController, MembersController],
  providers: [WorkspacesService, MembersService],
})
export class WorkspacesModule {}
