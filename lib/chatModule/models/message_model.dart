import 'content_model.dart';
import 'creator_model.dart';

class Message {
  final String id;
  final Creator creator;
  final String chatRoom;
  final Content content;
  bool isViewed;
  bool isDelivered;
  final DateTime createdAt;
  bool isLocal;

  Message({
    required this.id,
    required this.creator,
    required this.chatRoom,
    required this.content,
    this.isViewed = false,
    this.isDelivered = false,
    this.isLocal = false,
    required this.createdAt,
  });

  static Message jsonToMessage(Map messageData) => Message(
      id: messageData['_id'],
      creator: messageData['customer'] != null
          ? Creator.jsonToCreator(messageData['customer'])
          : Creator.jsonToCreator(messageData['employee']),
      chatRoom: messageData['chatRoom'],
      content: Content.jsonToContent(messageData['content']),
      isViewed: messageData['isViewed'] ?? false,
      isDelivered: messageData['isDelivered'] ?? false,
      createdAt: DateTime.parse(messageData['createdAt']).toLocal());
}
