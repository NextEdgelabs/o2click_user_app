class Notification {
  final String id;
  bool isViewed;
  final String userId;
  // final String featureId;
  final String title;
  // final String remarks;
  // final String? thumbnail;
  // final String type;
  final DateTime createdAt;
  // final String phone;
  // final String userName;
  // final Color avatarColor;

  Notification({
    required this.id,
    // this.phone = '',
    // this.userName = '',
    this.isViewed = false,
    required this.userId,
    // this.featureId = '',
    required this.title,
    // required this.remarks,
    // required this.thumbnail,
    // required this.type,
    required this.createdAt,
    // required this.avatarColor,
  });
}
