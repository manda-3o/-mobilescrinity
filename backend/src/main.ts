// main.ts
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import { IoAdapter } from '@nestjs/platform-socket.io';
import { PrismaService } from './prisma.service';
import { wsAuthMiddleware } from './ws-auth.middleware';
import { ServerOptions } from 'socket.io';

class AuthenticatedIoAdapter extends IoAdapter {
  constructor(private app) {
    super(app);
  }

  createIOServer(port: number, options?: ServerOptions) {
    const server = super.createIOServer(port, options);
    const prisma = this.app.get(PrismaService);
    server.use(wsAuthMiddleware(prisma));
    return server;
  }
}

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  app.enableCors({ origin: 'http://localhost:3000' });

  // injecte l'app dans l'adapter pour récupérer Prisma plus tard
  app.useWebSocketAdapter(new AuthenticatedIoAdapter(app));

  await app.listen(process.env.PORT ?? 5000, '0.0.0.0');
}
void bootstrap();
