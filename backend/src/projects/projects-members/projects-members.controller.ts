import { Controller, Get, Post, Body, Patch, Param, Delete } from '@nestjs/common';
import { ProjectsMembersService } from './projects-members.service';
import { CreateProjectsMemberDto } from './dto/create-projects-member.dto';
import { UpdateProjectsMemberDto } from './dto/update-projects-member.dto';

@Controller('projects/:projectId/members')
export class ProjectsMembersController {
  constructor(private readonly membersService: ProjectsMembersService) {}

  @Post()
  create(
    @Param('projectId') projectId: string,
    @Body() createDto: CreateProjectsMemberDto
  ) {
    return this.membersService.create(createDto, projectId );
  }

  @Get()
  findAll(@Param('projectId') projectId: string) {
    return this.membersService.findAll(projectId);
  }

  @Get(':id')
  findOne(@Param('id') id: string) {
    return this.membersService.findOne(id);
  }

  @Patch(':id')
  update(
    @Param('id') id: string,
    @Body() updateDto: UpdateProjectsMemberDto
  ) {
    return this.membersService.update(id, updateDto);
  }

  @Delete(':id')
  remove(@Param('id') id: string) {
    return this.membersService.remove(id);
  }
}
