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
  Address? currentAddress;
  List<Address>? addresses;
  String? countryCode;
  String? userRole;
  UserModal({
    required this.id,
    required this.fullName,
    required this.accessToken,
    required this.phone,
    required this.email,
    this.currentAddress,
    this.addresses,
    this.gender,
    this.dob,
    this.avatar,
    this.countryCode,
    this.userRole,
    this.fcmToken,
  });
}

class Address {
  int index;
  String type;
  String? residence;
  String? area;
  String city;
  String state;
  String pincode;
  String? landmark;
  Address({
    required this.index,
    required this.type,
    required this.residence,
    required this.area,
    required this.city,
    required this.state,
    required this.pincode,
    required this.landmark,
  });

  static Address jsonToAddress(Map addressData) => Address(
      index: addressData['index'],
      type: addressData['type'],
      residence: addressData['residence'],
      area: addressData['area'],
      city: addressData['city'],
      state: addressData['state'],
      pincode: addressData['pincode'],
      landmark: addressData['landmark']);
}
