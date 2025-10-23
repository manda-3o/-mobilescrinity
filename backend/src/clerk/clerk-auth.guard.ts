// /* eslint-disable @typescript-eslint/no-unsafe-call */
// /* eslint-disable @typescript-eslint/no-unsafe-return */
// /* eslint-disable @typescript-eslint/no-unsafe-argument */
// /* eslint-disable @typescript-eslint/no-unsafe-member-access */
// /* eslint-disable @typescript-eslint/no-unsafe-assignment */
// import {
//   Injectable,
//   CanActivate,
//   ExecutionContext,
//   UnauthorizedException,
//   Logger,
// } from '@nestjs/common';
// import { ClerkService } from '../clerk/clerk.service';
// import { Reflector } from '@nestjs/core';
// import { Request } from 'express';
// import { ROLES_KEY } from '../decorators/role.decorator';

// @Injectable()
// export class ClerkAuthGuard implements CanActivate {
//   constructor(
//     private clerkService: ClerkService,
//     private reflector: Reflector,
//   ) {}

//   private readonly logger = new Logger();

//   async canActivate(context: ExecutionContext): Promise<boolean> {
//     const request = context.switchToHttp().getRequest<Request>();
//     const isPublic = this.reflector.getAllAndOverride<boolean>('isPublic', [
//       context.getHandler(),
//       context.getClass(),
//     ]);

//     if (isPublic) {
//       return true;
//     }

//     const authHeader = request.headers.authorization;
//     if (!authHeader || !authHeader.startsWith('Bearer ')) {
//       throw new UnauthorizedException('No token provided');
//     }

//     const token = authHeader.split(' ')[1];
//     try {
//       const session = await this.clerkService.validateSession(token);
//       const userId = session.userId;
//       const user = await this.clerkService.getUser(userId);
//       const globaleRole = user.publicMetadata?.role || 'USER';
//       request['user'] = { id: userId, role: globaleRole };

//       const requiredRoles = this.reflector.get<string[]>(
//         ROLES_KEY,
//         context.getHandler(),
//       );
//       if (requiredRoles) {
//         const hasRole = await this.checkContextualRole(
//           userId,
//           requiredRoles,
//           request,
//         );
//         if (!hasRole) {
//           throw new UnauthorizedException(
//             `Role required : ${requiredRoles.join(', ')}`,
//           );
//         }
//       }

//       return true;
//     } catch (error) {
//       this.logger.error(error);
//       throw new UnauthorizedException('Invalid session');
//     }
//   }

//   private async checkContextualRole(
//     userId: string,
//     requiredRoles: string[],
//     request: Request,
//   ): Promise<boolean> {
//     const workspaceId = request.params?.workspaceId;
//     const projectId = request.params?.projectId;

//     if (workspaceId) {
//       const member = await this.clerkService.prisma.workspaceMember.findUnique({
//         where: { userId_workspaceId: { userId, workspaceId } },
//       });
//       return member && requiredRoles.includes(member.role);
//     } else if (projectId) {
//       const member = await this.clerkService.prisma.projectMember.findUnique({
//         where: { userId_projectId: { userId, projectId } },
//       });
//       return member && requiredRoles.includes(member.role);
//     }
//     return requiredRoles.includes(request['user'].role);
//   }
// }
