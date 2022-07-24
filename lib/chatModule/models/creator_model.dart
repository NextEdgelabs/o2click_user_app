class Creator {
  final String id;
  final String fullName;
  final String phone;
  String? avatar;
  final String? userRole;
  Creator({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.avatar,
    required this.userRole,
  });

  static Creator jsonToCreator(Map creatorData) => Creator(
      id: creatorData['_id'],
      fullName: creatorData['fullName'],
      phone: creatorData['phone'],
      avatar: creatorData['avatar'] ?? '',
      userRole: creatorData['userRole'] ?? '');
}
