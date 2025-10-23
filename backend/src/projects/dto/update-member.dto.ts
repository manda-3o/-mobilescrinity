import { RoleProject } from "generated/prisma";

export class UpdateMemberDto{
    projectId: string;
    role: RoleProject
    userId: string
}