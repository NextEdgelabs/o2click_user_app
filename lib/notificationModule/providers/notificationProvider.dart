import 'dart:core';

import 'package:flutter/cupertino.dart';

import '../../api.dart';
import '../../http_helper.dart';
import '../models/notification.dart';

class NotificationProvider with ChangeNotifier {
  List<Notifications> _notifications = [];
  num newNotificationCount = 0;

  List<Notifications> get notifications {
    return [..._notifications];
  }

  int _toSkip = 0;
  int _limit = 15;

  fetchUserNotifcation(
      {required String accessToken, bool isInitialFetch = false}) async {
    try {
      _toSkip = _notifications.length;
      if (isInitialFetch) {
        _notifications.clear();
        _toSkip = 0;
      }
      final url = '${webApi['domain']}${endPoint['fetchUserNotifcation']}';
      final body = {"toSkip": _toSkip, "limit": _limit, "userRole": 'Customer'};

      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);

      if (response['success']) {
        // _notifications.clear();
        response['result'].forEach((noti) {
          final newNoti = Notifications.jsonToNotification(noti);
          _notifications.add(newNoti);
        });
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch notifications'};
    }
  }

  fetchNewNotifcationCount({required String accessToken}) async {
    try {
      final url = '${webApi['domain']}${endPoint['fetchNewNotifcationCount']}';
      final body = {"userRole": 'Customer'};

      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);

      if (response['success']) {
        newNotificationCount = response['count'];
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to fetch notification count'
      };
    }
  }

  updateViewState(
      {required String notificationId, required String accessToken}) async {
    try {
      final url = '${webApi['domain']}${endPoint['updateViewState']}';
      final body = {"notificationId": notificationId};

      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);

      if (response['success']) {
        int i = _notifications.indexWhere((n) => n.id == notificationId);
        if (i != -1) {
          _notifications[i].isViewed = true;
          if (newNotificationCount > 0) newNotificationCount--;
        }
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to update view state'};
    }
  }

  reset() {
    _notifications = [];
    _toSkip = 0;
  }
}
