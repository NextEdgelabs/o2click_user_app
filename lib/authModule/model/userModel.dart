class UserModal {
  String firstName;
  String lastName;
  String phone;
  String email;
  String accessToken;
  String? avatar;
  String? fcmToken;
  String? gender;
  DateTime? dob;
  String? countryCode;
  String? userRole;
  UserModal({
    required this.firstName,
    required this.lastName,
    required this.accessToken,
    required this.phone,
    required this.email,
    this.gender,
    this.dob,
    this.avatar,
    this.countryCode,
    this.userRole,
    this.fcmToken,
  });
}
