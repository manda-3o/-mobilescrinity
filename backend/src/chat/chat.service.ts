import {
  Injectable,
  NotFoundException,
  UnauthorizedException,
  BadRequestException,
} from '@nestjs/common';
import { PrismaService } from 'src/prisma.service';
import {
  Message as PrismaMessage,
  Conversation as PrismaConversation,
  Prisma,
  User,
} from '@prisma/client';
import { FilesService } from 'src/files/files.service';

interface ChatFile {
  fileName: string;
  url: string;
  size: number;
}

export interface File {
  id: string;
  fileName: string; 
  url: string;
  size: number;
  type: string;
  uploadedAt: string; 
  uploadedBy: User; 
}

interface IncomingChatFile {
   fileName: string
   size: string
   objectKey: string
   url: string
   id: string
}

export interface Message {
  id: string;
  sender: User;
  receiver?: User;
  content: string;
  fileUrls?: string[];
  createdAt: string;
  read: boolean;
  conversationId: string;
  type: "DIRECT" | "WORKSPACE" | "PROJECT" | "TASK";
  files?: (File)[];
  status?: "pending" | "sent" | "error" | "deleted";
  tempId: string;
  showSentFlash?: boolean;
  deletedAt?: string | null;
}

@Injectable()
export class ChatService {
  constructor(public prisma: PrismaService, private readonly filesService: FilesService) {}

  async createMessage(data: Prisma.MessageCreateInput): Promise<PrismaMessage> {
    return this.prisma.message.create({ data });
  }

  async updateUserStatus(
    userId: string,
    status: 'online' | 'offline' | 'away',
  ): Promise<void> {
    await this.prisma.user.update({
      where: { id: userId },
      data: { status: status },
    });
  }

  async deleteMessage(userId: string, messageId: string): Promise<any> {
    const message = await this.prisma.message.findUnique({
      where: { id: messageId },
      include: { sender: true, conversation: true },
    });

    if (!message) {
      throw new NotFoundException(`Message with ID ${messageId} not found.`);
    }

    if (message.sender.id !== userId) {
      throw new UnauthorizedException(
        'You are not authorized to delete this message.',
      );
    }

    const deletedAt = new Date();
    const updatedMessage = await this.prisma.message.update({
      where: { id: messageId },
      data: {
        content: 'Message deleted.',
        status: 'deleted',
        deletedAt: deletedAt,
      },
      include: {
        sender: true,
        conversation: true,
      },
    });
    return updatedMessage;
  }

  async createDirectMessage(
    senderId: string,
    receiverId: string,
    content: string,
    files: IncomingChatFile[] = [],
  ): Promise<{
    message: PrismaMessage & { sender: User };
    conversationId: string;
    attachedFiles: File[];
  }> {
    await this.checkIfUserIsBlocked(senderId, receiverId);

    const conversation = await this.createOrFindConversation(senderId, receiverId);

    const message = await this.prisma.message.create({
      data: {
        content: content ?? null,
        sender: { connect: { id: senderId } },
        conversation: { connect: { id: conversation.id } },
        type: 'DIRECT',
      },
      include: { sender: true },
    });

    const attachedFiles: File[] = [];

    if (files.length > 0) {
      const filesToUpdate = files.filter(f => !!f.id) as Required<Pick<IncomingChatFile, 'id' | 'objectKey' | 'url' | 'fileName' | 'size'>>[];

      const updatedFiles = await this.prisma.$transaction(
        filesToUpdate.map(f =>
          this.prisma.file.update({
            where: { id: f.id },
            data: { targetType: 'MESSAGE', targetId: message.id },
            include: { uploadedBy: true },
          }),
        )
      );

      for (const uf of updatedFiles) {
        const url = await this.filesService.generateDownloadUrlByKey(uf.objectKey);
        attachedFiles.push({
          id: uf.id,
          fileName: uf.fileName,
          url,                        // ✅ URL signée
          size: uf.size,
          type: uf.contentType,
          uploadedAt: uf.uploadedAt.toISOString(),
          uploadedBy: uf.uploadedBy,
        });
      }
    }

    return { message, conversationId: conversation.id, attachedFiles };
  }



  async createOrFindConversation(
    senderId: string,
    receiverId: string,
  ): Promise<PrismaConversation> {
    let conversation = await this.prisma.conversation.findFirst({
      where: {
        OR: [
          { participantAId: senderId, participantBId: receiverId },
          { participantAId: receiverId, participantBId: senderId },
        ],
      },
    });

    if (!conversation) {
      conversation = await this.prisma.conversation.create({
        data: {
          participantAId: senderId,
          participantBId: receiverId,
        },
      });
    }

    return conversation;
  }

  async getMessages(userId: string, partnerId: string): Promise<Message[]> {
    const conversation = await this.prisma.conversation.findFirst({
      where: {
        OR: [
          { participantAId: userId, participantBId: partnerId },
          { participantAId: partnerId, participantBId: userId },
        ],
      },
    });

    if (!conversation) return [];

    const messages = await this.prisma.message.findMany({
      where: {
        conversationId: conversation.id,
        OR: [{ deletedByUserId: null }, { deletedByUserId: { not: userId } }],
      },
      include: {
        sender: true,
      },
      orderBy: { createdAt: "asc" },
    });

    const result: Message[] = [];

    for (const m of messages) {
      const files = await this.filesService.listByTarget("MESSAGE", m.id);

      const formattedFiles = await Promise.all(
        files.map(async (f) => {
          const url = await this.filesService.generateDownloadUrlByKey(f.objectKey);
          return {
            id: f.id,
            fileName: f.fileName,
            url,                   // ✅ URL signée pour le front
            size: f.size,
            type: f.contentType,
            uploadedAt: f.uploadedAt.toISOString(),
            uploadedBy: f.uploadedBy,
          };
        }),
      );

      result.push({
        id: m.id,
        sender: m.sender,
        receiver: undefined,
        content: m.content ?? "",
        fileUrls: formattedFiles.map(f => f.url),
        createdAt: m.createdAt.toISOString(),
        read: m.read,
        conversationId: m.conversationId ?? "",
        type: m.type,
        files: formattedFiles,
        status: (m.status as "pending" | "sent" | "error" | "deleted") ?? "sent",
        tempId: m.id,
        showSentFlash: false,
        deletedAt: m.deletedAt ? m.deletedAt.toISOString() : null,
      });
    }

    return result;
  }

  async markMessagesAsRead(userId: string, partnerExternalId: string) {
    const partner = await this.findUserByExternalId(partnerExternalId);
    if (!partner) throw new NotFoundException('Partner not found');

    const conversation = await this.prisma.conversation.findFirst({
      where: {
        OR: [
          { participantAId: userId, participantBId: partner.id },
          { participantAId: partner.id, participantBId: userId },
        ],
      },
    });

    if (!conversation) return;

    await this.prisma.message.updateMany({
      where: {
        conversationId: conversation.id,
        senderId: partner.id,
        read: false,
      },
      data: { read: true },
    });
  }

  async getConversationsForUser(userId: string): Promise<any[]> {
    const conversations = await this.prisma.conversation.findMany({
      where: {
        OR: [{ participantAId: userId }, { participantBId: userId }],
      },
      include: {
        messages: {
          where: {
            OR: [
              { deletedByUserId: null },
              { deletedByUserId: { not: userId } },
            ],
          },
          orderBy: { createdAt: 'desc' },
          take: 1,
        },
        participantA: true,
        participantB: true,
        archivedConversations: {
          where: { userId: userId },
          select: { id: true },
        },
      },
    });

    const conversationList = await Promise.all(
      conversations.map(async (conv) => {
        if (conv.archivedConversations.length > 0) {
          return null;
        }
        const participant =
          conv.participantAId === userId
            ? conv.participantB
            : conv.participantA;
        const lastMessage = conv.messages[0] || null;

        const unreadCount = await this.prisma.message.count({
          where: {
            conversationId: conv.id,
            senderId: participant.id,
            read: false,
            OR: [
              { deletedByUserId: null },
              { deletedByUserId: { not: userId } },
            ],
          },
        });

        const settings = await this.getChatSettings(
          userId,
          participant.externalId,
        );
        if (lastMessage?.status === 'deleted') {
          lastMessage.content = 'Message deleted.';
        }

        return {
          id: `conv_${participant.externalId}`,
          participant: {
            id: participant.id,
            externalId: participant.externalId,
            username: participant.username,
            email: participant.email,
            avatarUrl: participant.avatarUrl,
            status: settings.isBlocked ? 'offline' : participant.status,
          },
          lastMessage: lastMessage,
          unreadCount,
          isMuted: settings.isMuted,
          isBlocked: settings.isBlocked,
          hasBlockedPartner: settings.hasBlockedPartner,
          blockedByPartner: settings.blockedByPartner,
        };
      }),
    );
    return conversationList.filter(Boolean);
  }

  async searchUsers(query: string, currentUserId: string): Promise<User[]> {
    return this.prisma.user.findMany({
      where: {
        AND: [
          {
            username: {
              contains: query,
              mode: 'insensitive',
            },
          },
          {
            NOT: {
              id: currentUserId,
            },
          },
        ],
      },
    });
  }

  async findUserByExternalId(externalId: string): Promise<User | null> {
    const user = await this.prisma.user.findUnique({
      where: { externalId },
    });
    return user;
  }

  async getConversationByPartnerId(
    userId: string,
    partnerId: string,
  ): Promise<PrismaConversation | null> {
    return this.prisma.conversation.findFirst({
      where: {
        OR: [
          { participantAId: userId, participantBId: partnerId },
          { participantAId: partnerId, participantBId: userId },
        ],
      },
    });
  }

  async getChatSettings(userId: string, partnerExternalId: string) {
    const partner = await this.findUserByExternalId(partnerExternalId);
    if (!partner) throw new NotFoundException('Partner not found');

    const conversation = await this.prisma.conversation.findFirst({
      where: {
        OR: [
          { participantAId: userId, participantBId: partner.id },
          { participantAId: partner.id, participantBId: userId },
        ],
      },
    });

    let isMuted = false;
    let isBlocked = false;
    let hasBlockedPartner = false;
    let blockedByPartner = false;

    if (conversation) {
      const settings = await this.prisma.userConversationSettings.findUnique({
        where: {
          userId_conversationId: {
            userId,
            conversationId: conversation.id,
          },
        },
      });
      isMuted = settings?.isMuted ?? false;
    }

    const iBlockedPartner = await this.prisma.userBlock.findFirst({
      where: { blockerId: userId, blockedId: partner.id },
    });
    hasBlockedPartner = !!iBlockedPartner;

    const partnerBlockedMe = await this.prisma.userBlock.findFirst({
      where: { blockerId: partner.id, blockedId: userId },
    });
    blockedByPartner = !!partnerBlockedMe;

    isBlocked = hasBlockedPartner || blockedByPartner;

    return { isMuted, isBlocked, hasBlockedPartner, blockedByPartner };
  }

  async setConversationMuteStatus(
    userId: string,
    partnerExternalId: string,
    isMuted: boolean,
  ) {
    const partner = await this.findUserByExternalId(partnerExternalId);
    if (!partner) throw new NotFoundException('Partner not found');

    const conversation = await this.createOrFindConversation(
      userId,
      partner.id,
    );

    await this.prisma.userConversationSettings.upsert({
      where: {
        userId_conversationId: {
          userId,
          conversationId: conversation.id,
        },
      },
      update: { isMuted },
      create: {
        userId,
        conversationId: conversation.id,
        isMuted,
      },
    });
  }

  async clearChatHistoryForUser(userId: string, partnerExternalId: string) {
    const partner = await this.findUserByExternalId(partnerExternalId);
    if (!partner) throw new NotFoundException('Partner not found');

    const conversation = await this.prisma.conversation.findFirst({
      where: {
        OR: [
          { participantAId: userId, participantBId: partner.id },
          { participantAId: partner.id, participantBId: userId },
        ],
      },
    });

    if (!conversation) return;

    await this.prisma.message.updateMany({
      where: {
        conversationId: conversation.id,
        deletedByUserId: null,
      },
      data: {
        deletedByUserId: userId,
        deletedAt: new Date(),
      },
    });
  }

  async archiveConversationForUser(userId: string, partnerExternalId: string) {
    const partner = await this.findUserByExternalId(partnerExternalId);
    if (!partner) throw new NotFoundException('Partner not found');

    const conversation = await this.prisma.conversation.findFirst({
      where: {
        OR: [
          { participantAId: userId, participantBId: partner.id },
          { participantAId: partner.id, participantBId: userId },
        ],
      },
    });

    if (!conversation) return;

    await this.prisma.archivedConversation.upsert({
      where: {
        userId_conversationId: {
          userId: userId,
          conversationId: conversation.id,
        },
      },
      update: {},
      create: {
        userId: userId,
        conversationId: conversation.id,
      },
    });
  }

  async restoreConversationForUser(userId: string, partnerExternalId: string) {
    const partner = await this.findUserByExternalId(partnerExternalId);
    if (!partner) throw new NotFoundException('Partner not found');

    const conversation = await this.prisma.conversation.findFirst({
      where: {
        OR: [
          { participantAId: userId, participantBId: partner.id },
          { participantAId: partner.id, participantBId: userId },
        ],
      },
    });

    if (!conversation) return;

    await this.prisma.archivedConversation.deleteMany({
      where: {
        userId,
        conversationId: conversation.id,
      },
    });
  }

  async blockUser(blockerExternalId: string, blockedExternalId: string) {
    const blocker = await this.findUserByExternalId(blockerExternalId);
    const blocked = await this.findUserByExternalId(blockedExternalId);

    if (!blocker) {
      throw new NotFoundException(
        `Blocker user with externalId ${blockerExternalId} not found`,
      );
    }
    if (!blocked) {
      throw new NotFoundException(
        `User to block with externalId ${blockedExternalId} not found`,
      );
    }

    const existingBlock = await this.prisma.userBlock.findUnique({
      where: {
        blockerId_blockedId: {
          blockerId: blocker.id,
          blockedId: blocked.id,
        },
      },
    });

    if (existingBlock) throw new BadRequestException('User is already blocked');

    await this.prisma.userBlock.create({
      data: {
        blockerId: blocker.id,
        blockedId: blocked.id,
      },
    });

    const conversation = await this.createOrFindConversation(
      blocker.id,
      blocked.id,
    );
    await this.prisma.userConversationSettings.upsert({
      where: {
        userId_conversationId: {
          userId: blocker.id,
          conversationId: conversation.id,
        },
      },
      update: { isBlocked: true },
      create: {
        userId: blocker.id,
        conversationId: conversation.id,
        isBlocked: true,
      },
    });
  }

  async unblockUser(blockerExternalId: string, blockedExternalId: string) {
    const blocker = await this.findUserByExternalId(blockerExternalId);
    const blocked = await this.findUserByExternalId(blockedExternalId);
    if (!blocker) {
      throw new NotFoundException(
        `Blocker user with externalId ${blockerExternalId} not found`,
      );
    }
    if (!blocked) {
      throw new NotFoundException(
        `User to block with externalId ${blockedExternalId} not found`,
      );
    }

    await this.prisma.userBlock.delete({
      where: {
        blockerId_blockedId: {
          blockerId: blocker.id,
          blockedId: blocked.id,
        },
      },
    });
    const conversation = await this.createOrFindConversation(
      blocker.id,
      blocked.id,
    );
    await this.prisma.userConversationSettings.update({
      where: {
        userId_conversationId: {
          userId: blocker.id,
          conversationId: conversation.id,
        },
      },
      data: { isBlocked: false },
    });
  }

  async checkIfUserIsBlocked(senderId: string, receiverId: string) {
    const isBlocked = await this.prisma.userBlock.findFirst({
      where: {
        blockerId: receiverId,
        blockedId: senderId,
      },
    });

    if (isBlocked) {
      throw new UnauthorizedException('You have been blocked by this user.');
    }
  }
}
