import 'content_model.dart';
import 'creator_model.dart';

class Message {
  final String id;
  final String sender;
  final String sentBy;
  final String chatRoom;
  final Content content;
  bool isViewed;
  bool isDelivered;
  final DateTime createdAt;
  bool isLocal;

  Message({
    required this.id,
    required this.sender,
    required this.sentBy,
    required this.chatRoom,
    required this.content,
    this.isViewed = false,
    this.isDelivered = false,
    this.isLocal = false,
    required this.createdAt,
  });

  static Message jsonToMessage(Map messageData) => Message(
      id: messageData['_id'],
      sender: messageData['sender'],
      sentBy: messageData['sentBy'],
      chatRoom: messageData['chatRoom'],
      content: Content.jsonToContent(messageData['content']),
      isViewed: messageData['isViewed'] ?? false,
      isDelivered: messageData['isDelivered'] ?? false,
      createdAt: DateTime.parse(messageData['createdAt']).toLocal());
}
