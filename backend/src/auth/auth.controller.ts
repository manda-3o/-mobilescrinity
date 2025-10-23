// /* eslint-disable @typescript-eslint/no-unsafe-member-access */
// /* eslint-disable @typescript-eslint/no-unsafe-assignment */
// import {
//   Controller,
//   Post,
//   Body,
//   Req,
//   Res,
//   UseGuards,
//   BadRequestException,
//   UnauthorizedException,
// } from '@nestjs/common';
// import { AuthService } from './auth.service';
// import { Clerk } from '@clerk/clerk-sdk-node';
// import { Request, Response } from 'express';
// import { User } from '@clerk/clerk-sdk-node';
// import { WebhookEvent, UserWebhookEvent } from '@clerk/clerk-sdk-node';
// import { ClerkAuthGuard } from '../clerk/clerk-auth.guard';

// interface ExtendedClerkWithVerifyWebhook extends ReturnType<typeof Clerk> {
//   verifyWebhook(args: {
//     signature: string;
//     secret: string;
//     body: Buffer;
//   }): WebhookEvent;
// }

// function isUserWebhookEvent(event: WebhookEvent): event is UserWebhookEvent {
//   return ['user.created', 'user.updated', 'user.deleted'].includes(event.type);
// }

// @Controller('webhooks')
// export class AuthController {
//   private readonly clerk: ExtendedClerkWithVerifyWebhook;

//   constructor(private readonly authService: AuthService) {
//     const secretKey = process.env.CLERK_SECRET_KEY as string;
//     if (!secretKey) {
//       throw new Error('CLERK_SECRET_KEY is not defined in .env');
//     }
//     this.clerk = Clerk({ secretKey }) as ExtendedClerkWithVerifyWebhook;
//   }

//   @Post()
//   async handleWebhook(
//     @Req() req: Request,
//     @Res() res: Response,
//   ): Promise<void> {
//     const signature = req.headers['clerk-signature'];
//     const secret = process.env.CLERK_WEBHOOK_SIGNING_SECRET;

//     if (!signature || !secret) {
//       res.status(400).json({ error: 'Missing signature or secret' });
//       return;
//     }

//     try {
//       const rawEvent: WebhookEvent = this.clerk.verifyWebhook({
//         signature: Array.isArray(signature) ? signature[0] : signature,
//         secret,
//         body: req.body as Buffer,
//       });

//       if (!isUserWebhookEvent(rawEvent)) {
//         throw new Error('Unsupported webhook event type');
//       }

//       const event: WebhookEvent = rawEvent;
//       const { type, data } = event;
//       console.log('Webhook received :', type);

//       switch (type) {
//         case 'user.created':
//         case 'user.updated':
//           if (!data || typeof data !== 'object' || !('id' in data)) {
//             throw new Error('Invalid user data in webhook');
//           }
//           await this.authService.syncUserFromClerk(data as unknown as User);
//           break;
//         case 'user.deleted':
//           if (
//             !data ||
//             typeof data !== 'object' ||
//             typeof (data as { id: string }).id !== 'string'
//           ) {
//             throw new Error('Invalid user ID in webhook');
//           }
//           await this.authService.deleteUserFromClerk(
//             (data as { id: string }).id,
//           );
//           break;
//       }

//       if (!['user.created', 'user.updated', 'user.deleted'].includes(type)) {
//         throw new Error(`Unsupported webhook event type: ${type as string}`);
//       }
//       res.status(200).json({ received: true });
//     } catch (error: unknown) {
//       console.error('Webhook verification failed:', error);
//       res.status(400).json({ error: 'Invalid webhook signature' });
//     }
//   }

//   @Post('assign-role')
//   @UseGuards(ClerkAuthGuard)
//   async assignRole(
//     @Body()
//     body: {
//       userId: string;
//       workspaceId?: string;
//       projectId?: string;
//       role: string;
//       subProjectId?: string;
//     },
//     @Req() req: Request,
//   ) {
//     const currentUser = req['user'];
//     if (currentUser.role !== 'ADMIN' && currentUser.id !== body.userId) {
//       throw new UnauthorizedException('Only admins can assign roles');
//     }

//     if (body.workspaceId) {
//       await this.authService.assignWorkspaceRole(
//         body.userId,
//         body.workspaceId,
//         body.role,
//       );
//     } else if (body.projectId) {
//       await this.authService.assignProjectRole(
//         body.userId,
//         body.projectId,
//         body.role,
//         body.subProjectId,
//       );
//     } else {
//       throw new BadRequestException('workspaceId or projectId is required');
//     }

//     return { success: true, message: 'Role assigned' };
//   }
// }
