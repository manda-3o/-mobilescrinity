// /* eslint-disable @typescript-eslint/no-unsafe-call */
// /* eslint-disable @typescript-eslint/no-unsafe-assignment */
// /* eslint-disable @typescript-eslint/no-unsafe-member-access */
// import { Injectable } from '@nestjs/common';
// import { PrismaService } from '../../prisma/prisma-.service';
// import { Clerk } from '@clerk/clerk-sdk-node';
// import { User as ClerkUser } from '@clerk/clerk-sdk-node/dist/types';
// import { UserRole, WorkspaceRole, ProjectRole } from '@prisma/client';

// @Injectable()
// export class AuthService {
//   private readonly clerkClient: ReturnType<typeof Clerk>;

//   constructor(private prisma: PrismaService) {
//     const secretKey = process.env.CLERK_SECRET_KEY;
//     if (!secretKey) {
//       throw new Error('CLERK_SECRET_KEY is not defined in .env');
//     }
//     this.clerkClient = Clerk({ secretKey });
//   }

//   async syncUserFromClerk(clerkUser: ClerkUser) {
//     const {
//       id: clerkId,
//       emailAddresses,
//       firstName,
//       lastName,
//       publicMetadata,
//     } = clerkUser;
//     const email = emailAddresses[0].emailAddress;
//     const name = `${firstName ?? ''} ${lastName ?? ''}`.trim() || 'User';
//     const roleString = (publicMetadata?.role as string) || 'USER';
//     const role =
//       {
//         USER: UserRole.USER,
//         READER: UserRole.READER,
//         MEMBER: UserRole.MEMBER,
//         MANAGER: UserRole.MANAGER,
//         OWNER: UserRole.OWNER,
//         ADMIN: UserRole.ADMIN,
//       }[roleString] || UserRole.USER;

//     await this.clerkClient.users.updateUser(clerkId, {
//       publicMetadata: { role: roleString },
//     });
//     await this.prisma.user.upsert({
//       where: { clerkId },
//       create: { clerkId, email, username: name, role },
//       update: { email, username: name, role },
//     });
//   }

//   async assignWorkspaceRole(userId: string, workspaceId: string, role: string) {
//     const prismaRole =
//       {
//         OWNER: WorkspaceRole.OWNER,
//         MANAGER: WorkspaceRole.MANAGER,
//         MEMBER: WorkspaceRole.MEMBER,
//         READER: WorkspaceRole.READER,
//       }[role] || WorkspaceRole.MEMBER;
//     await this.prisma.workspaceMember.upsert({
//       where: { userId_workspaceId: { userId, workspaceId } },
//       create: { userId, workspaceId, role: prismaRole },
//       update: { role: prismaRole },
//     });
//   }

//   async assignProjectRole(
//     userId: string,
//     projectId: string,
//     role: string,
//     subProjectId?: string,
//   ) {
//     const prismaRole =
//       {
//         OWNER: ProjectRole.OWNER,
//         MANAGER: ProjectRole.MANAGER,
//         MEMBER: ProjectRole.MEMBER,
//         READER: ProjectRole.READER,
//       }[role] || ProjectRole.MEMBER;
//     const effectiveSubProjectId = subProjectId || '';
//     await this.prisma.projectMember.upsert({
//       where: { userId_projectId: { userId, projectId } },
//       create: {
//         userId,
//         projectId,
//         subProjectId: effectiveSubProjectId,
//         role: prismaRole,
//       },
//       update: { role: prismaRole, subProjectId: effectiveSubProjectId },
//     });
//   }

//   async deleteUserFromClerk(clerkId: string) {
//     await this.clerkClient.users.deleteUser(clerkId);
//     await this.prisma.user.update({
//       where: { clerkId },
//       data: {},
//     });
//   }
// }
