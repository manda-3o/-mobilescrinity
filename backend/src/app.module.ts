import { Module } from '@nestjs/common';
import { AppController } from './app.controller';
import { ConfigModule } from '@nestjs/config';
import { ProjectsModule } from './projects/projects.module';
import { WorkspacesModule } from './workspaces/workspaces.module';
import { TasksModule } from './tasks/tasks.module';
import { TagsModule } from './tags/tags.module';
import { TaskTagsModule } from './task-tags/task-tags.module';
import { InvitationsModule } from './invitations/invitations.module';
import { UsersModule } from './users/users.module';
import { ColumnsModule } from './projects/columns/columns.module';
import { AppService } from './app.service';
import { ChatModule } from './chat/chat.module';
import { ServeStaticModule } from '@nestjs/serve-static';
import { join } from 'path';
import { ScheduleModule } from '@nestjs/schedule';
import { ReminderModule } from './reminder/reminder.module';
import { FilesModule } from './files/files.module';

@Module({
  imports: [ConfigModule.forRoot(), 
    ScheduleModule.forRoot(), ReminderModule, 
    ProjectsModule, 
    WorkspacesModule, 
    TasksModule, 
    TagsModule, 
    TaskTagsModule, 
    InvitationsModule, 
    ColumnsModule, 
    UsersModule, 
    FilesModule,
    UsersModule,
    ChatModule,
    ServeStaticModule.forRoot({
      rootPath: join(__dirname, '..', 'uploads'),
      serveRoot: '/uploads/',
    }),
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
