// ws-auth.middleware.ts
import { Socket } from 'socket.io';
import { UnauthorizedException } from '@nestjs/common';
import { PrismaService } from './prisma.service';
import { jwtVerify, JWTPayload, importJWK } from 'jose';

let cachedJWKS: any = null;
let cachedAt = 0;
const JWKS_TTL = 1000 * 60 * 60; // 1h

const ISSUER = process.env.CLERK_ISSUER!;
const JWKS_URL = `${ISSUER}/.well-known/jwks.json`;

async function getJWK(kid?: string) {
  const now = Date.now();
  if (!cachedJWKS || now - cachedAt > JWKS_TTL) {
    const res = await fetch(JWKS_URL);
    if (!res.ok) throw new Error(`Failed to fetch JWKS ${res.status}`);
    cachedJWKS = await res.json();
    cachedAt = now;
  }
  if (kid) {
    return cachedJWKS.keys.find((k: any) => k.kid === kid) ?? cachedJWKS.keys[0];
  }
  return cachedJWKS.keys[0];
}

export interface AuthenticatedSocket extends Socket {
  user: { id: string; externalId: string };
}

export const wsAuthMiddleware = (prisma: PrismaService) => {
  return async (client: AuthenticatedSocket, next: (err?: Error) => void) => {
    try {
      const token = client.handshake.auth?.token;
      console.log('[WS] handshake token present:', !!token);
      if (!token) {
        console.error('[WS] No token provided in handshake.auth');
        return next(new UnauthorizedException('Authentication token missing.'));
      }

      // get kid from JWT header (safe parse)
      const parts = token.split('.');
      if (parts.length !== 3) throw new Error('Invalid JWT format');
      const header = JSON.parse(Buffer.from(parts[0], 'base64').toString('utf8'));
      const jwk = await getJWK(header.kid);
      const publicKey = await importJWK(jwk);
      const { payload }: { payload: JWTPayload } = await jwtVerify(token, publicKey);

      // payload.sub should be the Clerk user id
      const user = await prisma.user.findUnique({ where: { externalId: payload.sub } });
      if (!user) {
        console.error('[WS] user not found for externalId=', payload.sub);
        return next(new UnauthorizedException('User not found.'));
      }

      client.user = { externalId: user.externalId, id: user.id };
      next();
    } catch (err) {
      console.error('[WS] Auth error:', err);
      next(new UnauthorizedException('Authentication failed.'));
    }
  };
};
