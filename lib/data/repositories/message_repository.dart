import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/datasources/remote/message_remote_datasource.dart';
import 'package:scrinite/domain/entities/message.dart' as domain_message;
import 'package:dartz/dartz.dart' as dartz;

class MessageRepository {
  final MessageRemoteDataSource remoteDataSource;

  MessageRepository(this.remoteDataSource);

  Future<dartz.Either<Failure, List<domain_message.Message>>> getMessages(
    String conversationId,
  ) async {
    try {
      final messages = await remoteDataSource.getMessages(conversationId);
      final entities = messages
          .map((m) => domain_message.Message(
                id: m.id,
                content: m.content,
                senderId: m.senderId,
                sentAt: m.sentAt,
              ))
          .toList();
      return dartz.Right(entities);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }

  Future<dartz.Either<Failure, domain_message.Message>> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    try {
      final message = await remoteDataSource.sendMessage(
        conversationId: conversationId,
        content: content,
      );
      final entity = domain_message.Message(
        id: message.id,
        content: message.content,
        senderId: message.senderId,
        sentAt: message.sentAt,
      );
      return dartz.Right(entity);
    } catch (e) {
      return dartz.Left(ServerFailure(e.toString()));
    }
  }
}
