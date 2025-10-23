import { ProjecType } from "generated/prisma";

export class CreateProjectDto {
  title: string;
  content?: string;
  startDate?: string;
  dueDate?: string;
  workspaceId?: string;
  parentId?: string
  type: ProjecType
}
