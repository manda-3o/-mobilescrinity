import 'package:flutter/material.dart';
import 'package:scrinite/domain/usecases/message/get_messages_usecase.dart';
import 'package:scrinite/domain/entities/message.dart' as domain_message;

class MessageProvider with ChangeNotifier {
  final GetMessagesUseCase getMessagesUseCase;
  List<domain_message.Message> _messages = [];

  List<domain_message.Message> get messages => _messages;

  MessageProvider(this.getMessagesUseCase);

  Future<void> fetchMessages(String conversationId) async {
    final result = await getMessagesUseCase(conversationId);
    result.fold((failure) => null, (messages) {
      _messages = messages;
      notifyListeners();
    });
  }
}
