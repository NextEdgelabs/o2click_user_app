import 'package:flutter/cupertino.dart';
import 'package:o2click/chatModule/models/creator_model.dart';
import 'package:o2click/chatModule/models/message_model.dart';

import '../../api.dart';
import '../../http_helper.dart';

class ChatProvider with ChangeNotifier {
  int _toSkip = 0;
  int _limit = 20;
  List<Message> _messages = [];
  List<Message> get messages => [..._messages];

  createNewMessage(
      {required Map<String, String> messageBody,
      required Map<String, String> files,
      required String messageId,
      required String accessToken}) async {
    try {
      final url = '${webApi['domain']}${endPoint['createNewMessage']}';
      final body = messageBody;

      final response = await RemoteServices.formDataRequest(
          method: 'POST',
          url: url,
          body: body,
          files: files,
          accessToken: accessToken);

      if (response['success']) {
        final newMessage = Message.jsonToMessage(response['result']);
        int i = _messages.indexWhere((msg) => msg.id == messageId);
        if (i != -1) {
          _messages[i] = newMessage;
        }
      } else {
        int i = _messages.indexWhere((msg) => msg.id == messageId);
        if (i != -1) {
          _messages.removeAt(i);
        }
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to send message'};
    }
  }

  addMessagse(Message message) {
    _messages.add(message);
    notifyListeners();
  }

  fetchMessages(
      {required Map messageBody,
      required String accessToken,
      bool isInitialFetch = false,
      bool isLongPulling = false}) async {
    try {
      _toSkip = _messages.length;
      if (isInitialFetch) {
        _toSkip = 0;
        _messages.clear();
      }
      if (isLongPulling) {
        messageBody['time'] = _messages.last.createdAt.toString();
      }
      messageBody['skip'] = _toSkip.toString();
      messageBody['limit'] = _limit.toString();
      final url = '${webApi['domain']}${endPoint['fetchMessages']}';
      final body = messageBody;

      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);

      if (response['success']) {
        List<Message> newMessages = [];

        response['result'].forEach((msg) {
          final newMessage = Message.jsonToMessage(msg);
          newMessages.add(newMessage);
        });

        if (isLongPulling) {
          _messages.addAll(newMessages);
        } else {
          newMessages = newMessages.reversed.toList();
          newMessages.addAll(_messages);
          _messages = newMessages;
        }
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch messages'};
    }
  }
}
