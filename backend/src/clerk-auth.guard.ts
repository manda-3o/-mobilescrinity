/* eslint-disable @typescript-eslint/no-redundant-type-constituents */
/* eslint-disable @typescript-eslint/no-unsafe-argument */
/* eslint-disable @typescript-eslint/no-unsafe-member-access */
/* eslint-disable @typescript-eslint/no-unsafe-assignment */
import {
  CanActivate,
  ExecutionContext,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import { jwtVerify, importJWK, JWTPayload } from 'jose';
import { Request } from 'express';
import { PrismaService } from './prisma.service';

const ISSUER = process.env.CLERK_ISSUER!;
const JWKS_URL = `${ISSUER}/.well-known/jwks.json`;

let clerkJwks: any | null = null;
@Injectable()
export class ClerkAuthGuard implements CanActivate {
  constructor(private readonly prisma: PrismaService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const req: Request = context.switchToHttp().getRequest();
    const authHeader = req.headers['authorization'];

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      throw new UnauthorizedException('Token missing or poorly trained');
    }
    const token = authHeader.split(' ')[1];
    try {
      // 1. Récupérer les clés Clerk (JWKS)
      if (!clerkJwks) {
        const res = await fetch(JWKS_URL);
        if (!res.ok) {
          throw new UnauthorizedException('Failure to recover JWKS keys.');
        }
        clerkJwks = await res.json();
      }
      // 2. Importer la première clé publique du JWKS (c’est suffisant)
      const jwk = clerkJwks.keys[0];
      const publicKey = await importJWK(jwk);
      // 3. Vérifier le JWT avec la clé Clerk
      const { payload }: { payload: JWTPayload } = await jwtVerify(
        token,
        publicKey,
        {
          issuer: ISSUER,
          clockTolerance: 5,
        },
      );

      // 4. Ajouter l’info utilisateur dans la requête
      const user = await this.prisma.user.findUnique({
        where: { externalId: payload.sub },
      });

      if (!user) {
        throw new UnauthorizedException('User not found.');
      }

      req['user'] = user;
      return true;
    } catch (error) {
      console.error('Clerk JWT validation error:', error);
      throw new UnauthorizedException('Token disabled or incorrect signature');
    }
  }
}
