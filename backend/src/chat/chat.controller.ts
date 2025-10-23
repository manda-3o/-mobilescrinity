/* eslint-disable @typescript-eslint/no-unsafe-call */
/* eslint-disable @typescript-eslint/no-unsafe-member-access */
/* eslint-disable @typescript-eslint/no-unsafe-argument */
/* eslint-disable @typescript-eslint/no-unsafe-assignment */
import {
  Controller,
  Get,
  Delete,
  Param,
  UseGuards,
  Req,
  Query,
  NotFoundException,
  HttpCode,
  Post,
  UseInterceptors,
  UploadedFiles,
  Body,
} from '@nestjs/common';
import { FilesInterceptor } from '@nestjs/platform-express';
import { diskStorage } from 'multer';
import { v4 as uuidv4 } from 'uuid';
import * as path from 'path';
import { ChatService } from './chat.service';
import { ClerkAuthGuard } from 'src/clerk-auth.guard';
import { Request } from 'express';
import { File } from 'multer';

@Controller('chat')
@UseGuards(ClerkAuthGuard)
export class ChatController {
  constructor(private chatService: ChatService) {}

  @Get('conversations')
  async getConversations(@Req() req: Request) {
    const userId = req.user.id;
    return this.chatService.getConversationsForUser(userId);
  }

  @Get('messages/:partnerExternalId')
  async getMessages(
    @Req() req: Request,
    @Param('partnerExternalId') partnerExternalId: string,
  ) {
    const userId = req.user.id;
    const partner =
      await this.chatService.findUserByExternalId(partnerExternalId);
    if (!partner) {
      throw new NotFoundException('Partner user not found.');
    }
    return this.chatService.getMessages(userId, partner.id);
  }

  @Post('upload')
  @UseInterceptors(
    FilesInterceptor('files', 10, {
      storage: diskStorage({
        destination: './uploads',
        filename: (req, file, cb) => {
          const uniqueSuffix = uuidv4();
          const extname = path.extname(file.originalname);
          cb(null, `${uniqueSuffix}${extname}`);
        },
      }),
    }),
  )
  uploadFiles(@UploadedFiles() files: File[]) {
    const fileData = files.map((file) => ({
      url: `${process.env.BACKEND_URL}/uploads/${file.filename}`,
      name: file.originalname,
      size: file.size,
    }));

    return { files: fileData };
  }

  @Delete('messages/:messageId')
  @HttpCode(204)
  async deleteMessage(
    @Req() req: Request,
    @Param('messageId') messageId: string,
  ) {
    const userId = req.user.id;
    await this.chatService.deleteMessage(userId, messageId);
  }

  @Get('users/search')
  async searchUsers(@Req() req: Request, @Query('term') term: string) {
    if (!term || term.length < 2) {
      return [];
    }
    const userId = req.user.id;
    return this.chatService.searchUsers(term, userId);
  }

  @Get('users/:externalId')
  async getUserData(@Param('externalId') externalId: string) {
    return this.chatService.findUserByExternalId(externalId);
  }

  @Get('settings/:partnerExternalId')
  async getChatSettings(
    @Req() req: Request,
    @Param('partnerExternalId') partnerExternalId: string,
  ) {
    const userId = req.user.id;
    return this.chatService.getChatSettings(userId, partnerExternalId);
  }
}
