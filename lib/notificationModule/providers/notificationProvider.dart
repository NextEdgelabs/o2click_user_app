import 'dart:core';

import 'package:flutter/cupertino.dart';

class NotificationProvider with ChangeNotifier {
  List<Notification> _notifications = [];

  List<Notification> get notifications {
    return [..._notifications];
  }

  int toSkip = 0;
  int limit = 15;

  reset() {
    _notifications = [];
    toSkip = 0;
  }
}
