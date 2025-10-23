import 'package:scrinite/core/errors/failures.dart';
import 'package:scrinite/data/repositories/message_repository.dart';
import 'package:scrinite/domain/entities/message.dart';
import 'package:dartz/dartz.dart' as dartz;

class GetMessagesUseCase {
  final MessageRepository repository;

  GetMessagesUseCase(this.repository);

  Future<dartz.Either<Failure, List<Message>>> call(
      String conversationId) async {
    return await repository.getMessages(conversationId);
  }
}
