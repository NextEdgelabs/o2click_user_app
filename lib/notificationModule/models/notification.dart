class Notifications {
  final String id;
  bool isViewed;
  final String userId;
  final String featureId;
  final String title;
  final String body;
  final String? thumbnail;
  final String type;
  final DateTime createdAt;
  final String? employee;
  final String? manager;
  final String? avatar;
  final String? senderName;

  Notifications({
    required this.id,
    this.isViewed = false,
    required this.userId,
    this.featureId = '',
    required this.title,
    required this.body,
    required this.thumbnail,
    required this.type,
    required this.createdAt,
    this.employee,
    this.manager,
    this.avatar,
    this.senderName,
  });

  static Notifications jsonToNotification(Map notificationData) =>
      Notifications(
        id: notificationData['_id'],
        userId: notificationData['customer'],
        title: notificationData['title'],
        body: notificationData['body'] ?? '',
        thumbnail: notificationData['thumbnail'],
        type: notificationData['type'],
        createdAt: DateTime.parse(notificationData['createdAt']).toLocal(),
        isViewed: notificationData['isViewed'] ?? false,
        featureId: notificationData['featureId'] ?? '',
        employee: notificationData['employee'],
        manager: notificationData['manager'],
        avatar: notificationData['avatar'],
        senderName: notificationData['senderName'],
      );
}
