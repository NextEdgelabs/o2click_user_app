class UserModal {
  String id;
  String fullName;
  String phone;
  String email;
  String accessToken;
  String? avatar;
  String? fcmToken;
  String? gender;
  DateTime? dob;
  // Address? currentAddress;
  List<Address> addresses;
  String? countryCode;
  String? userRole;
  num walletBalance;
  UserModal({
    this.id = '',
    required this.fullName,
    required this.accessToken,
    required this.phone,
    required this.email,
    // this.currentAddress,
    this.addresses = const [],
    this.gender,
    this.dob,
    this.avatar,
    this.countryCode,
    this.userRole,
    this.fcmToken,
    required this.walletBalance,
  });
}

class Address {
  String id;
  bool isDefault;
  String type;
  String? residence;
  String? area;
  String city;
  String state;
  String pincode;
  String? landmark;
  Address({
    required this.id,
    this.isDefault = false,
    required this.type,
    required this.residence,
    required this.area,
    required this.city,
    required this.state,
    required this.pincode,
    required this.landmark,
  });

  static Address jsonToAddress(Map addressData) => Address(
      id: addressData['_id'] ?? '',
      isDefault: addressData['isDefault'] ?? false,
      type: addressData['type'],
      residence: addressData['residence'],
      area: addressData['area'],
      city: addressData['city'],
      state: addressData['state'],
      pincode: addressData['pincode'],
      landmark: addressData['landmark']);

  static Map addressToJson(Address address) => {
        "type": address.type,
        "residence": address.residence,
        "area": address.area,
        "city": address.city,
        "state": address.state,
        "pincode": address.pincode,
        "landmark": address.landmark,
      };
}
