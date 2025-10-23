/* eslint-disable @typescript-eslint/no-unsafe-call */
/* eslint-disable @typescript-eslint/no-unsafe-member-access */
/* eslint-disable @typescript-eslint/no-unsafe-assignment */
/* eslint-disable @typescript-eslint/no-floating-promises */
import {
  WebSocketGateway,
  WebSocketServer,
  SubscribeMessage,
  MessageBody,
  ConnectedSocket,
  OnGatewayConnection,
  OnGatewayDisconnect,
} from '@nestjs/websockets';
import { Server } from 'socket.io';
import { ChatService } from './chat.service';
import { AuthenticatedSocket } from '../ws-auth.middleware';
import {
  UsePipes,
  ValidationPipe,
  NotFoundException,
  Logger,
} from '@nestjs/common';
import { promises as fs } from 'fs';
import * as path from 'path';
import { v4 as uuidv4 } from 'uuid';
import { Interval } from '@nestjs/schedule';

interface SendMessageData {
  receiverId: string;
  content: string;
  files: {
   fileName: string
   size: string
   objectKey: string
   url: string
   id: string
  }[];
  tempId: string;
}

@UsePipes(new ValidationPipe())
@WebSocketGateway({
  cors: { origin: '*' },
})
export class ChatGateway implements OnGatewayConnection, OnGatewayDisconnect {
  @WebSocketServer()
  server: Server;

  private readonly logger = new Logger(ChatGateway.name);

  private activeConnections = new Map<string, Set<string>>();

  private heartbeatTimestamps = new Map<string, number>();

  constructor(private chatService: ChatService) {}

  handleConnection(client: AuthenticatedSocket) {
    const { id: userId } = client.user;
    this.logger.log(`User ${userId} connected with socket ${client.id}`);

    this.heartbeatTimestamps.set(client.id, Date.now());

    if (!this.activeConnections.has(userId)) {
      this.activeConnections.set(userId, new Set());
      this.chatService.updateUserStatus(userId, 'online');
      this.server.emit('userStatusChanged', { userId, status: 'online' });
      this.logger.log(`User ${userId} marked as online`);
    }

    this.activeConnections.get(userId)!.add(client.id);
    this.logger.log(
      `User ${userId} now has ${this.activeConnections.get(userId)!.size} active connections`,
    );
  }

  handleDisconnect(client: AuthenticatedSocket) {
    const { id: userId } = client.user;
    this.logger.log(`User ${userId} disconnected socket ${client.id}`);

    this.heartbeatTimestamps.delete(client.id);

    if (this.activeConnections.has(userId)) {
      this.activeConnections.get(userId)!.delete(client.id);

      if (this.activeConnections.get(userId)!.size === 0) {
        this.activeConnections.delete(userId);
        this.chatService.updateUserStatus(userId, 'offline');
        this.server.emit('userStatusChanged', { userId, status: 'offline' });
        this.logger.log(
          `User ${userId} marked as offline (no active connections)`,
        );
      } else {
        this.logger.log(
          `User ${userId} still has ${this.activeConnections.get(userId)!.size} active connections`,
        );
      }
    }
  }

  @SubscribeMessage('heartbeat')
  handleHeartbeat(@ConnectedSocket() client: AuthenticatedSocket) {
    this.heartbeatTimestamps.set(client.id, Date.now());
    client.emit('heartbeat-ack', { timestamp: Date.now() });
  }

  @Interval(30000)
  cleanupStaleConnections() {
    const now = Date.now();
    const timeout = 60000;

    for (const [userId, socketIds] of this.activeConnections.entries()) {
      const staleSocketIds = new Set<string>();

      for (const socketId of socketIds) {
        const lastHeartbeat = this.heartbeatTimestamps.get(socketId) || 0;
        const socket = this.server.sockets.sockets.get(socketId);

        if (!socket || !socket.connected || now - lastHeartbeat > timeout) {
          staleSocketIds.add(socketId);
        }
      }

      for (const staleSocketId of staleSocketIds) {
        socketIds.delete(staleSocketId);
        this.heartbeatTimestamps.delete(staleSocketId);
        this.logger.log(
          `Cleaned up stale socket ${staleSocketId} for user ${userId}`,
        );
      }

      if (socketIds.size === 0) {
        this.activeConnections.delete(userId);
        this.chatService.updateUserStatus(userId, 'offline');
        this.server.emit('userStatusChanged', { userId, status: 'offline' });
        this.logger.log(
          `User ${userId} marked as offline due to stale connections cleanup`,
        );
      }
    }
  }

  isUserOnline(userId: string): boolean {
    return (
      this.activeConnections.has(userId) &&
      this.activeConnections.get(userId)!.size > 0
    );
  }

  getActiveConnectionsCount(userId: string): number {
    return this.activeConnections.get(userId)?.size || 0;
  }

  @SubscribeMessage('joinDmRoom')
  async handleJoinDmRoom(
    @MessageBody() data: { partnerExternalId: string },
    @ConnectedSocket() client: AuthenticatedSocket,
  ) {
    const { id: userId } = client.user;
    const { partnerExternalId } = data;

    const partner =
      await this.chatService.findUserByExternalId(partnerExternalId);
    if (!partner) {
      throw new Error('Partner not found.');
    }

    const roomName = [userId, partner.id].sort().join('_');
    client.join(roomName);
    this.logger.log(
      `User ${userId} joined DM room with ${partner.id} (room: ${roomName})`,
    );
  }

  @SubscribeMessage('sendMessage')
async handleSendMessage(
  @MessageBody() data: SendMessageData,
  @ConnectedSocket() client: AuthenticatedSocket,
) {
  const { id: senderId } = client.user;
  const { receiverId, content, files, tempId } = data;

  try {
    await this.chatService.checkIfUserIsBlocked(senderId, receiverId);

    // Créer le message et attacher les fichiers
    const { message, conversationId, attachedFiles } =
      await this.chatService.createDirectMessage(
        senderId,
        receiverId,
        content,
        files, // ici files déjà "pré-uploadés"
      );

    const messageToEmit: any = {
      id: message.id,
      sender: message.sender, // contient id, externalId, username, avatarUrl...
      receiver: undefined,
      content: message.content ?? '',
      fileUrls: attachedFiles.map((f) => f.url).filter(Boolean),
      createdAt: message.createdAt.toISOString(),
      read: message.read ?? false,
      conversationId,
      type: message.type,
      files: (files || []).map((f: any) => ({
        id: f.id,
        fileName: f.fileName,
        size: f.size,
        objectKey: f.objectKey,
        url: f.url,
      })),
      status: message.status ?? 'sent',
      tempId: tempId ?? null,
      showSentFlash: true,
      deletedAt: message.deletedAt ? message.deletedAt.toISOString() : null,
    };

    const roomName = [senderId, receiverId].sort().join('_');
    this.server.to(roomName).emit('receiveMessage', messageToEmit);

    // Notifier le socket du receveur si connecté
    const receiverSocket = Array.from(this.server.sockets.sockets.values()).find(
      (s) => s['user']?.id === receiverId,
    );

    if (receiverSocket) {
      receiverSocket.emit('newConversationMessage', messageToEmit);
      if (!receiverSocket.rooms.has(roomName)) {
        receiverSocket.join(roomName);
      }
    } else {
      this.logger.log(`Receiver ${receiverId} not connected`);
    }
  } catch (error) {
    client.emit('error', {
      message: error.message || 'Failed to send message',
    });
    console.error('Error sending message via WebSocket:', error);
  }
}



  @SubscribeMessage('markMessagesAsRead')
  async handleMarkMessagesAsRead(
    @MessageBody() data: { partnerExternalId: string },
    @ConnectedSocket() client: AuthenticatedSocket,
  ) {
    const { id: userId } = client.user;
    const { partnerExternalId } = data;

    try {
      await this.chatService.markMessagesAsRead(userId, partnerExternalId);

      client.emit('messagesMarkedAsRead', {
        partnerExternalId,
        success: true,
      });

      const partner =
        await this.chatService.findUserByExternalId(partnerExternalId);
      if (partner) {
        const partnerSocket = Array.from(
          this.server.sockets.sockets.values(),
        ).find((s) => s['user'].externalId === partner.externalId);

        if (partnerSocket) {
          partnerSocket.emit('messagesReadByPartner', {
            readerExternalId: client.user.externalId,
          });
        }
      }
    } catch (error) {
      client.emit('error', {
        message: error.message || 'Failed to mark messages as read.',
      });
      console.error('Error marking messages as read:', error);
    }
  }

  @SubscribeMessage('deleteMessage')
  async handleDeleteMessage(
    @MessageBody() data: { messageId: string; partnerId: string },
    @ConnectedSocket() client: AuthenticatedSocket,
  ) {
    const { id: userId } = client.user;
    const { messageId, partnerId } = data;

    try {
      const updatedMessage = await this.chatService.deleteMessage(
        userId,
        messageId,
      );

      const roomName = [userId, partnerId].sort().join('_');
      this.server.to(roomName).emit('messageUpdated', updatedMessage);
    } catch (error) {
      client.emit('error', {
        message: error.message || 'Failed to delete message',
      });
      console.error('Error deleting message via WebSocket:', error);
    }
  }

  @SubscribeMessage('clearChatHistory')
  async handleClearConversation(
    @MessageBody() data: { partnerExternalId: string },
    @ConnectedSocket() client: AuthenticatedSocket,
  ) {
    const { id: userId } = client.user;
    const { partnerExternalId } = data;

    try {
      const partner =
        await this.chatService.findUserByExternalId(partnerExternalId);
      if (!partner) {
        throw new Error('Partner not found.');
      }

      await this.chatService.clearChatHistoryForUser(userId, partnerExternalId);

      const conversation = await this.chatService.getConversationByPartnerId(
        userId,
        partner.id,
      );
      if (conversation) {
        client.emit('conversationCleared', { conversationId: conversation.id });
      } else {
        throw new Error('Conversation not found.');
      }
    } catch (error) {
      client.emit('error', {
        message: error.message || 'Failed to clear conversation history.',
      });
      console.error('Error clearing conversation via WebSocket:', error);
    }
  }

  @SubscribeMessage('archiveConversation')
  async handleArchiveConversation(
    @MessageBody() data: { partnerExternalId: string },
    @ConnectedSocket() client: AuthenticatedSocket,
  ) {
    const { id: userId } = client.user;
    const { partnerExternalId } = data;

    try {
      const partner =
        await this.chatService.findUserByExternalId(partnerExternalId);
      if (!partner) {
        throw new NotFoundException('Partner not found.');
      }

      const conversation = await this.chatService.getConversationByPartnerId(
        userId,
        partner.id,
      );
      if (!conversation) {
        throw new NotFoundException('Conversation not found.');
      }

      await this.chatService.archiveConversationForUser(
        userId,
        partnerExternalId,
      );

      client.emit('conversationArchived', {
        conversationId: `conv_${partnerExternalId}`,
        participant: {
          id: partner.id,
          externalId: partner.externalId,
          username: partner.username,
          email: partner.email,
          avatarUrl: partner.avatarUrl,
          status: partner.status,
        },
      });
    } catch (error) {
      client.emit('error', {
        message: error.message || 'Failed to archive conversation.',
      });
      console.error('Error archiving conversation via WebSocket:', error);
    }
  }

  @SubscribeMessage('restoreConversation')
  async handleRestoreConversation(
    @MessageBody() data: { partnerExternalId: string },
    @ConnectedSocket() client: AuthenticatedSocket,
  ) {
    const { id: userId } = client.user;
    const { partnerExternalId } = data;
    try {
      const partner =
        await this.chatService.findUserByExternalId(partnerExternalId);
      if (!partner) throw new NotFoundException('Partner not found.');

      const conversation = await this.chatService.getConversationByPartnerId(
        userId,
        partner.id,
      );
      if (!conversation) throw new NotFoundException('Conversation not found.');

      await this.chatService.restoreConversationForUser(
        userId,
        partnerExternalId,
      );

      client.emit('conversationRestored', {
        conversationId: `conv_${partnerExternalId}`,
        participant: {
          id: partner.id,
          externalId: partner.externalId,
          username: partner.username,
          email: partner.email,
          avatarUrl: partner.avatarUrl,
          status: partner.status,
        },
      });
    } catch (error) {
      client.emit('error', {
        message: error.message || 'Failed to restore conversation.',
      });
      console.error('Error restoring conversation via WebSocket:', error);
    }
  }

  @SubscribeMessage('muteNotification')
  async handleToggleMute(
    @MessageBody() data: { partnerExternalId: string; isMuted: boolean },
    @ConnectedSocket() client: AuthenticatedSocket,
  ) {
    const { id: userId } = client.user;
    const { partnerExternalId, isMuted } = data;

    try {
      await this.chatService.setConversationMuteStatus(
        userId,
        partnerExternalId,
        isMuted,
      );

      const partner =
        await this.chatService.findUserByExternalId(partnerExternalId);
      if (!partner) {
        throw new Error('Partner not found.');
      }

      const conversation = await this.chatService.getConversationByPartnerId(
        userId,
        partner.id,
      );
      if (conversation) {
        client.emit('conversationMuteStatusUpdated', {
          partnerExternalId,
          isMuted,
          participant: {
            id: partner.id,
            externalId: partner.externalId,
            username: partner.username,
            email: partner.email,
            avatarUrl: partner.avatarUrl,
            status: partner.status,
          },
        });
      } else {
        throw new Error('Conversation not found.');
      }
    } catch (error) {
      client.emit('error', {
        message: error.message || 'Failed to mute/unmute conversation.',
      });
      console.error('Error toggling mute status via WebSocket:', error);
    }
  }

  @SubscribeMessage('blockUser')
  async handleBlockUser(
    @MessageBody() data: { partnerExternalId: string },
    @ConnectedSocket() client: AuthenticatedSocket,
  ) {
    const { externalId: userExternalId } = client.user;
    const { id: userId } = client.user;
    const { partnerExternalId } = data;
    try {
      await this.chatService.blockUser(userExternalId, partnerExternalId);

      const partner =
        await this.chatService.findUserByExternalId(partnerExternalId);
      if (partner) {
        const conversation = await this.chatService.getConversationByPartnerId(
          userId,
          partner.id,
        );
        if (conversation) {
          client.emit('userBlocked', {
            partnerExternalId,
            hasBlockedPartner: true,
            blockedByPartner: false,
            isBlocked: true,
            participant: {
              id: partner.id,
              externalId: partner.externalId,
              username: partner.username,
              email: partner.email,
              avatarUrl: partner.avatarUrl,
              status: partner.status,
            },
          });
          const partnerSocket = Array.from(
            this.server.sockets.sockets.values(),
          ).find((s) => s['user'].externalId === partner.externalId);
          if (partnerSocket) {
            partnerSocket.emit('youHaveBeenBlocked', {
              blockerId: userExternalId,
              hasBlockedPartner: false,
              blockedByPartner: true,
              isBlocked: true,
            });
          }
        }
      }
    } catch (error) {
      console.error('Error blocking user:', error);
      if (error instanceof NotFoundException) {
        client.emit('error', {
          message: 'User not found or no longer exists.',
        });
      } else {
        client.emit('error', {
          message: error.message || 'Failed to block user.',
        });
      }
    }
  }

  @SubscribeMessage('unblockUser')
  async handleUnblockUser(
    @MessageBody() data: { partnerExternalId: string },
    @ConnectedSocket() client: AuthenticatedSocket,
  ) {
    const { externalId: userExternalId } = client.user;
    const { id: userId } = client.user;
    const { partnerExternalId } = data;
    try {
      await this.chatService.unblockUser(userExternalId, partnerExternalId);

      const partner =
        await this.chatService.findUserByExternalId(partnerExternalId);
      if (partner) {
        const conversation = await this.chatService.getConversationByPartnerId(
          userId,
          partner.id,
        );
        if (conversation) {
          client.emit('userUnblocked', {
            partnerExternalId,
            hasBlockedPartner: false,
            blockedByPartner: false,
            isBlocked: false,
            participant: {
              id: partner.id,
              externalId: partner.externalId,
              username: partner.username,
              email: partner.email,
              avatarUrl: partner.avatarUrl,
              status: partner.status,
            },
          });
          const partnerSocket = Array.from(
            this.server.sockets.sockets.values(),
          ).find((s) => s['user'].externalId === partner.externalId);
          if (partnerSocket) {
            partnerSocket.emit('youHaveBeenUnblocked', {
              unblockerId: userExternalId,
              hasBlockedPartner: false,
              blockedByPartner: false,
              isBlocked: false,
            });
          }
        }
      }
    } catch (error) {
      client.emit('error', {
        message: error.message || 'Failed to unblock user.',
      });
      console.error('Error unblocking user via WebSocket:', error);
    }
  }
}
