class UserModal {
  String fullName;
  String phone;
  String email;
  String accessToken;
  String? avatar;
  String? fcmToken;
  String? gender;
  DateTime? dob;
  String? address;
  String? countryCode;
  String? userRole;
  UserModal({
    required this.fullName,
    required this.accessToken,
    required this.phone,
    required this.email,
    this.address,
    this.gender,
    this.dob,
    this.avatar,
    this.countryCode,
    this.userRole,
    this.fcmToken,
  });
}
