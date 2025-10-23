// /* eslint-disable @typescript-eslint/no-unsafe-return */
// /* eslint-disable @typescript-eslint/no-unsafe-call */
// /* eslint-disable @typescript-eslint/no-unsafe-member-access */
// /* eslint-disable @typescript-eslint/no-unsafe-assignment */
// import { Injectable } from '@nestjs/common';
// import { Clerk } from '@clerk/clerk-sdk-node';

// @Injectable()
// export class ClerkService {
//   private clerkClient = Clerk({ secretKey: process.env.CLERK_SECRET_KEY });
//   prisma: any;

//   async validateSession(sessionToken: string): Promise<any> {
//     console.log('Validating session with token:', sessionToken);
//     const result = await this.clerkClient.verifyToken(sessionToken);
//     console.log('Validation result:', result);
//     return result;
//   }

//   getUser(userId: string): Promise<any> {
//     return this.clerkClient.users.getUser(userId);
//   }

//   async getUserRole(userId: string): Promise<string> {
//     const user = await this.getUser(userId);
//     const role =
//       user.publicMetadata && typeof user.publicMetadata === 'object'
//         ? user.publicMetadata.role
//         : 'USER';
//     return typeof role === 'string' ? role : 'USER';
//   }
// }
