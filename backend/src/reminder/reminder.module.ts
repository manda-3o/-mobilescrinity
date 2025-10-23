// reminder.module.ts
import { Module } from '@nestjs/common';
import { ReminderService } from './reminder.service';
import { PrismaService } from 'src/prisma.service';

@Module({
  providers: [ReminderService, PrismaService],
})
export class ReminderModule {}
