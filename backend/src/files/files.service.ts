import { Injectable, NotFoundException, BadRequestException } from '@nestjs/common';
import { PrismaService } from '../prisma.service';
import { MinioService } from './minio.service';
import { v4 as uuidv4 } from 'uuid';
import { TypeCible } from 'generated/prisma';

@Injectable()
export class FilesService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly minioService: MinioService,
  ) {}

  async generateUploadUrl(userId: string, fileName: string, targetType: string, targetId: string) {
    if (!fileName) throw new BadRequestException('File name required');
    const objectKey = `${targetType}/${targetId}/${uuidv4()}-${fileName}`;

    const url = await this.minioService.generatePresignedPutUrl(objectKey);

    return { url, objectKey };
  }

  async confirmUpload(
    userId: string,
    fileName: string,
    objectKey: string,
    size: number,
    targetType: TypeCible,
    targetId: string,
    contentType: string, // <-- ajoute ici
  ) {
    const file = await this.prisma.file.create({
      data: {
        fileName,
        objectKey,
        size: size,
        uploadedAt: new Date(),
        uploadedById: userId,
        targetType,
        targetId,
        bucket: process.env.MINIO_BUCKET ?? "",
        contentType, 
      },
    });
    return file;
  }


  async generateDownloadUrl(fileId: string, userId: string) {
    const file = await this.prisma.file.findUnique({
      where: { id: fileId },
      include: {
        uploadedBy: {
          select: { id: true, username: true },
        },
      },
    });

    if (!file) throw new NotFoundException('File not found');
    // Optionnel : vérifier que userId a accès
    return this.minioService.generatePresignedGetUrl(file.objectKey);
  }

  async deleteFile(fileId: string, userId: string) {
    const file = await this.prisma.file.findUnique({ where: { id: fileId } });
    if (!file) throw new NotFoundException('File not found');
    // Optionnel : vérifier que userId a accès
    await this.minioService.removeObject(file.objectKey);
    await this.prisma.file.delete({ where: { id: fileId } });
    return { success: true };
  }

  async listByTarget(targetType: TypeCible, targetId: string) {
    const files = await this.prisma.file.findMany({
      where: {
        targetType,
        targetId,
        deletedAt: null,
      },
      orderBy: { uploadedAt: 'desc' },
      include: {
        uploadedBy: {
          select: {
            id: true,
            username: true,
            email: true,
            avatarUrl: true,
            externalId: true,
            unreadMessageCounts: true,
            status: true
          },
        },
      },
    });

    return files;
  }

  async generateDownloadUrlByKey(objectKey: string) {
    return this.minioService.generatePresignedGetUrl(objectKey);
  }

  async countByTarget(targetType: TypeCible, targetId: string) {
    const count = await this.prisma.file.count({
      where: {
        targetType,
        targetId,
        deletedAt: null,
      },
    });

    return { count };
  }

}

