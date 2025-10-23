import { RoleWorkspace } from "generated/prisma";

export class WorkspaceResponseDto {
    id: string;
    name: string; 
    isArchived: boolean;
    userRole?: RoleWorkspace
}
