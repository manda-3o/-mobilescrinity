import { RoleProject } from "generated/prisma";

export class MemberResponseDto{
    id: string
    projectId: string;
    role: RoleProject
    userId: string
}