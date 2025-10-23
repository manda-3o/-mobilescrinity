import { Controller, Get, Post, Body, Patch, Param, Delete, Req, UseGuards } from '@nestjs/common';
import { TaskMembersService } from './task-member.service';
import { CreateTaskMemberDto } from './dto/create-task-member.dto';
import { UpdateTaskMemberDto } from './dto/update-task-member.dto';
import { ClerkAuthGuard } from 'src/clerk-auth.guard';

@Controller('tasks/:taskId/members')
@UseGuards(ClerkAuthGuard)
export class TaskMembersController {
  constructor(private readonly service: TaskMembersService) {}

  @Post()
  create(@Param('taskId') taskId: string, @Body() dto: CreateTaskMemberDto, @Req() req) {
    const user = req.user
    return this.service.create({ ...dto}, user);
  }

  @Get()
  findAll(@Param('taskId') taskId: string) {
    return this.service.findAll(taskId);
  }

  @Patch(':id')
  update(@Param('id') id: string, @Body() dto: UpdateTaskMemberDto) {
    return this.service.update(id, dto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.service.remove(id);
  }
}
