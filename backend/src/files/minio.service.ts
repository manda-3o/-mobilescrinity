import { Injectable } from '@nestjs/common';
import { Client } from 'minio';

@Injectable()
export class MinioService {
  private readonly minioClient: Client;
  private readonly bucket: string;

  constructor() {
    this.bucket = process.env.MINIO_BUCKET ?? "";
    this.minioClient = new Client({
        endPoint: process.env.MINIO_ENDPOINT ?? "",
        port: parseInt(process.env.MINIO_PORT ?? "9000", 10),
        useSSL: false,
        accessKey: process.env.MINIO_ROOT_USER,
        secretKey: process.env.MINIO_ROOT_PASSWORD,
    });

  }

  async generatePresignedPutUrl(objectKey: string, expires = 60 * 5): Promise<string> {
    return this.minioClient.presignedPutObject(this.bucket, objectKey, expires);
  }

  async generatePresignedGetUrl(objectKey: string, expires = 60 * 5): Promise<string> {
    return this.minioClient.presignedGetObject(this.bucket, objectKey, expires);
  }

  async removeObject(objectKey: string): Promise<void> {
    await this.minioClient.removeObject(this.bucket, objectKey);
  }

  async bucketExists(): Promise<boolean> {
    return this.minioClient.bucketExists(this.bucket);
  }
}
