import { PartialType } from '@nestjs/mapped-types';
import { CreateProjectsMemberDto } from './create-projects-member.dto';

export class UpdateProjectsMemberDto extends PartialType(CreateProjectsMemberDto) {}
