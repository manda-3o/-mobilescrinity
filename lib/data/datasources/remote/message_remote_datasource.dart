import 'package:scrinite/core/network/dio_client.dart';
import 'package:scrinite/data/models/message_model.dart';

class MessageRemoteDataSource {
  final DioClient dioClient;

  MessageRemoteDataSource(this.dioClient);

  Future<List<MessageModel>> getMessages(String conversationId) async {
    final response = await dioClient.dio.get(
      '/conversations/$conversationId/messages',
    );
    return (response.data as List)
        .map((json) => MessageModel.fromJson(json))
        .toList();
  }

  Future<MessageModel> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    final response = await dioClient.dio.post(
      '/conversations/$conversationId/messages',
      data: {'content': content},
    );
    return MessageModel.fromJson(response.data);
  }
}
