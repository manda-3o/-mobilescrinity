import { ProjecType } from "generated/prisma";

export class ResponseProjectDto {
  id: string;
  title: string;
  content: string | null;
  createdAt: string;
  startDate?: string;
  dueDate?: string;
  isArchived: boolean;
  workspaceId: string | null;
  parentId: string | null
  type: ProjecType
}
