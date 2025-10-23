// src/files/files.controller.ts
import { Controller, Post, Body, Param, Get, Delete, UseGuards, Req, Query } from '@nestjs/common';
import { FilesService } from './files.service';
import { TypeCible } from 'generated/prisma';
import { ClerkAuthGuard } from 'src/clerk-auth.guard';

@Controller()
@UseGuards(ClerkAuthGuard)
export class FilesController {
  constructor(private readonly filesService: FilesService) {}

  @Post('files/presign-upload')
  async presignUpload(
    @Req() req,
    @Body('fileName') fileName: string,
    @Body('targetType') targetType: string,
    @Body('targetId') targetId: string,
  ) {
    const userId = req.user.id;
    return this.filesService.generateUploadUrl(userId, fileName, targetType, targetId);
  }

  @Post('files/confirm-upload')
  async confirmUpload(
    @Req() req,
    @Body('fileName') fileName: string,
    @Body('objectKey') objectKey: string,
    @Body('size') size: number,
    @Body('targetType') targetType: TypeCible,
    @Body('targetId') targetId: string,
    @Body('contentType') contentType: string,
  ) {
    const userId = req.user.id;
    return this.filesService.confirmUpload(
      userId,
      fileName,
      objectKey,
      size,
      targetType,
      targetId,
      contentType,
    );
  }
  
  

  // **NEW** list files by target used by frontend
  @Get('targets/:type/:id/files')
  async listFilesByTarget(
    @Param('type') type: TypeCible,
    @Param('id') id: string,
    @Req() req,
  ) {
    return this.filesService.listByTarget(type, id);
  }

  @Get('files/by-key/url')
  async getUrlByKey(@Query('objectKey') objectKey: string) {
    const decodedKey = decodeURIComponent(objectKey);
    console.log("Received key is", decodedKey)
    return { url: await this.filesService.generateDownloadUrlByKey(decodedKey) };
  }

  @Get('files/:id/url')
  async getDownloadUrl(@Param('id') fileId: string, @Req() req) {
    const userId = req.user.id;
    const url = await this.filesService.generateDownloadUrl(fileId, userId);
    return { url };
  }

  @Delete('files/:id')
  async deleteFile(@Param('id') fileId: string, @Req() req) {
    const userId = req.user.id;
    return this.filesService.deleteFile(fileId, userId);
  }

  @Get('targets/:type/:id/files/count')
  async countFilesByTarget(
    @Param('type') type: TypeCible,
    @Param('id') id: string,
    @Req() req,
  ) {
    return this.filesService.countByTarget(type, id);
  }

  
}
