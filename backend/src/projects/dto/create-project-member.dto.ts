import { RoleProject } from "generated/prisma";


export class CreateProjectMemberDto{
    projectId: string;
    role: RoleProject
    userId: string
}