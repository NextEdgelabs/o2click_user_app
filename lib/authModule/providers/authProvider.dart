import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../../authModule/model/userModel.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:localstorage/localstorage.dart';
import '../../api.dart';
import '../../http_helper.dart';

class AuthProvider with ChangeNotifier {
  final LocalStorage storage = LocalStorage('O2CLICK');

  String helpLink = '';
  String razorPayId = '';

  int adminContact = 0;
  List bannerImages = [];

  Map selectedLanguage = {}; // adaptLang

  int tax = 18;

  late UserModal user;

// get app config from DBDB
  getAppConfig(String type) async {
    final url = '${webApi['domain']}${endPoint['fetchAppConfig']}';
    var str = json.encode({"type": type});
    print(str);
    try {
      final response = await http.post(Uri.parse(url),
          body: str, headers: {"Content-Type": "application/json"});
      final responseData = json.decode(response.body);
      if (responseData['success']) {
        if (type == "Razorpay") {
          razorPayId = responseData['result']['value'];
        } else if (type.contains("Customer-")) {
          selectedLanguage = responseData['result']['value'];
        } else if (type == "Tax") {
          tax = responseData['result']['value'] ?? 18;
        }
      }
      return responseData;
      // return responseData['result'];
    } catch (error) {
      print(error);
      throw error;
    }
  }

  fetchCommonAppConfig(String commonType) async {
    final url = '${webApi['domain']}${endPoint['fetchCommonAppConfig']}';
    var str = json.encode({"commonType": commonType});
    print(str);
    try {
      final response = await http.post(Uri.parse(url),
          body: str, headers: {"Content-Type": "application/json"});
      final responseData = json.decode(response.body);
      return responseData['result'];
    } catch (error) {
      print(error);
      throw error;
    }
  }

  fetchPolicy(String state) async {
    final url = '${webApi['domain']}${endPoint['fetchPolicy']}';
    var str = json.encode({"state": state});
    try {
      final response = await http.post(Uri.parse(url),
          body: str, headers: {"Content-Type": "application/json"});
      final responseData = json.decode(response.body);
      return responseData['result'];
    } catch (error) {
      print(error);
      throw error;
    }
  }

  // get app config from DB
  getFreshChatConfig() async {
    final url = '${webApi['domain']}${endPoint['fetchFreshChatDetail']}';
    var str = json.encode({});
    print(str);
    try {
      final response = await http.post(Uri.parse(url),
          body: str, headers: {"Content-Type": "application/json"});
      final responseData = json.decode(response.body);
      print(responseData['detail']);
      return responseData['detail'];
    } catch (error) {
      print(error);
      throw error;
    }
  }

  isUserExists({
    String phone = '',
    String email = '',
    String thirdPartyLoginId = '',
    String accessToken = '',
  }) async {
    String? fcmToken = await FirebaseMessaging.instance.getToken();

    final url = '${webApi['domain']}${endPoint['isUserExists']}';
    var str = json.encode({
      "userRole": "Customer",
      "phone": phone,
      "email": email,
      "thirdPartyLoginId": thirdPartyLoginId,
      "accessToken": accessToken,
      'fcmToken': fcmToken!
    });

    try {
      final response = await http.post(Uri.parse(url),
          body: str, headers: {"Content-Type": "application/json"});
      final responseData = json.decode(response.body);
      if (responseData['message'] == 'User Already exists') {
        List<Address> addresses = [];
        if (responseData['result']['addresses'] != null) {
          responseData['result']['addresses'].forEach((address) {
            addresses.add(Address.jsonToAddress(address));
          });
        }
        UserModal fetchedUser = UserModal(
          id: responseData['result']['_id'],
          fullName: responseData['result']['fullName'],
          addresses: addresses,
          // currentAddress: responseData['result']['currentAddress'] != null
          //     ? Address.jsonToAddress(responseData['result']['currentAddress'])
          //     : null,
          phone: responseData['result']['phone'],
          email: responseData['result']['email'],
          accessToken: responseData['accessToken'],
          avatar: responseData['result']['avatar'] ?? '',
          gender: responseData['result']['gender'] ?? '',
          dob: responseData['result']['dob'] == null
              ? null
              : DateTime.parse(responseData['result']['dob']).toLocal(),
          countryCode: responseData['result']['countryCode'],
          userRole: responseData['result']['role'],
          fcmToken: fcmToken,
          walletBalance: responseData['result']['walletBalance'] ?? 0,
        );
        await storage.ready;
        storage.setItem(
            'accessToken',
            json.encode(
              {
                "token": responseData['accessToken'],
                "phone": responseData['result']['phone'],
              },
            ));
        user = fetchedUser;
      }
      return responseData;
    } catch (error) {
      print(error);
    }
  }

  register(Map<String, dynamic> userData) async {
    var body = json.encode(userData);
    final headers = {'Content-Type': 'application/json'};

    final url = Uri.parse('${webApi['domain']}${endPoint['register']}');
    try {
      final response = await http.post(url, body: body, headers: headers);
      final responseData = json.decode(response.body);
      if (responseData['success']) {
        List<Address> addresses = [];
        if (responseData['result']['addresses'] != null) {
          responseData['result']['addresses'].forEach((address) {
            addresses.add(Address.jsonToAddress(address));
          });
        }
        UserModal fetchedUser = UserModal(
          id: responseData['result']['_id'],
          fullName: responseData['result']['fullName'],
          addresses: addresses,
          // currentAddress: responseData['result']['currentAddress'] != null
          //     ? Address.jsonToAddress(responseData['result']['currentAddress'])
          //     : null,
          phone: responseData['result']['phone'],
          email: responseData['result']['email'],
          gender: responseData['result']['gender'] ?? '',
          dob: responseData['result']['dob'] == null
              ? null
              : DateTime.parse(responseData['result']['dob']).toLocal(),
          countryCode: responseData['result']['countryCode'],
          userRole: responseData['result']['userRole'],
          accessToken: responseData['accessToken'],
          avatar: responseData['result']['avatar'] ?? '',
          walletBalance: responseData['result']['walletBalance'] ?? 0,
          fcmToken: userData['fcmToken'],
        );
        await storage.ready;
        storage.setItem(
          'accessToken',
          json.encode({
            'token': responseData['accessToken'],
            "phone": responseData['result']['phone'],
          }),
        );

        user = fetchedUser;
        notifyListeners();
        return responseData;
      } else {
        return responseData;
      }
    } catch (e) {
      print(e);
      return false;
    }
  }

  deleteFCMToken() async {
    var body = json.encode({
      'fcmToken': user.fcmToken,
      'userRole': 'Customer',
    });
    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${user.accessToken}'
    };
    final url = Uri.parse('${webApi['domain']}${endPoint['deleteFCMToken']}');
    try {
      final response = await http.put(url, body: body, headers: headers);
      final responseData = json.decode(response.body);
      if (!responseData['success']) {
      } else {
        notifyListeners();
        return;
      }
    } catch (e) {
      print(e);
    }
  }

  updateProfile(
      {required Map<String, String> userBody,
      required String accessToken}) async {
    final body = json.encode({});
    try {
      userBody['userRole'] = "Customer";
      final url = '${webApi['domain']}${endPoint['updateProfile']}';
      var request = http.MultipartRequest('PUT', Uri.parse(url));
      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken'
      };
      request.fields.addAll(userBody);
      if (userBody['avatar'] != null && userBody['avatar'] != '') {
        request.files.add(
            await http.MultipartFile.fromPath('avatar', userBody['avatar']!));
      }
      request.headers.addAll(headers);
      http.StreamedResponse response = await request.send();
      final respStr = await response.stream.bytesToString();
      final responseData = json.decode(respStr);
      if (responseData['success']) {
        List<Address> addresses = [];
        if (responseData['result']['addresses'] != null) {
          responseData['result']['addresses'].forEach((address) {
            addresses.add(Address.jsonToAddress(address));
          });
        }
        UserModal fetchedUser = UserModal(
          id: responseData['result']['_id'],
          fullName: responseData['result']['fullName'],
          addresses: addresses,
          // currentAddress: responseData['result']['currentAddress'] != null
          //     ? Address.jsonToAddress(responseData['result']['currentAddress'])
          //     : null,
          phone: responseData['result']['phone'],
          email: responseData['result']['email'],
          countryCode: user.countryCode,
          userRole: user.userRole,
          dob: DateTime.parse(responseData['result']['dob']),
          gender: responseData['result']['gender'],
          accessToken: accessToken,
          fcmToken: user.fcmToken,
          avatar: responseData['result']['avatar'] == null
              ? ''
              : responseData['result']['avatar'],
          walletBalance: responseData['result']['walletBalance'] ?? 0,
        );
        user = fetchedUser;
        notifyListeners();
        return responseData;
      } else {
        return {"success": false, "message": "Failed to update profile"};
      }
    } catch (e) {
      print(e);
      throw e;
    }
  }

  setDefaultAddress(
      {required Map<String, String> userBody,
      required String accessToken}) async {
    final url = '${webApi['domain']}${endPoint['manageAddress']}';
    var request = http.MultipartRequest('PUT', Uri.parse(url));

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken'
    };
    request.fields.addAll(userBody);
    request.headers.addAll(headers);
    http.StreamedResponse response = await request.send();
    final respStr = await response.stream.bytesToString();
    final responseData = json.decode(respStr);
    if (responseData['success']) {
      List<Address> addresses = [];
      if (responseData['result']['addresses'] != []) {
        responseData['result']['addresses'].forEach((address) {
          addresses.add(Address.jsonToAddress(address));
        });
      }
      UserModal fetchedUser = UserModal(
        id: responseData['result']['_id'],
        fullName: responseData['result']['fullName'],
        addresses: addresses,
        // currentAddress: responseData['result']['currentAddress'] != null
        //     ? Address.jsonToAddress(responseData['result']['currentAddress'])
        //     : null,
        phone: responseData['result']['phone'],
        email: responseData['result']['email'],
        countryCode: user.countryCode,
        userRole: user.userRole,
        dob: DateTime.parse(responseData['result']['dob']),
        gender: responseData['result']['gender'],
        accessToken: accessToken,
        fcmToken: user.fcmToken,
        avatar: responseData['result']['avatar'] == null
            ? ''
            : responseData['result']['avatar'],
        walletBalance: responseData['result']['walletBalance'] ?? 0,
      );
      user = fetchedUser;
      notifyListeners();
    }
    return responseData;
  }

  //pass addressId and deleteAddress in map.
  deleteAddress(
      {required Map<String, String> userBody,
      required String accessToken}) async {
    final url = '${webApi['domain']}${endPoint['manageAddress']}';
    var request = http.MultipartRequest('PUT', Uri.parse(url));

    var headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $accessToken'
    };
    request.fields.addAll(userBody);
    request.headers.addAll(headers);
    http.StreamedResponse response = await request.send();
    final respStr = await response.stream.bytesToString();
    final responseData = json.decode(respStr);
    if (responseData['success']) {
      List<Address> addresses = [];
      if (responseData['result']['addresses'] != []) {
        responseData['result']['addresses'].forEach((address) {
          addresses.add(Address.jsonToAddress(address));
        });
      }
      UserModal fetchedUser = UserModal(
        id: responseData['result']['_id'],
        fullName: responseData['result']['fullName'],
        addresses: addresses,
        // currentAddress: responseData['result']['currentAddress'] != null
        //     ? Address.jsonToAddress(responseData['result']['currentAddress'])
        //     : null,
        phone: responseData['result']['phone'],
        email: responseData['result']['email'],
        countryCode: user.countryCode,
        userRole: user.userRole,
        dob: DateTime.parse(responseData['result']['dob']),
        gender: responseData['result']['gender'],
        accessToken: accessToken,
        fcmToken: user.fcmToken,
        avatar: responseData['result']['avatar'] == null
            ? ''
            : responseData['result']['avatar'],
        walletBalance: responseData['result']['walletBalance'] ?? 0,
      );
      user = fetchedUser;
      notifyListeners();
    }
    return responseData;
  }

  manageAddress({
    required Map<String, String> userBody,
    required String accessToken,
    bool addressUpdate = false,
  }) async {
    // final body = json.encode({});
    try {
      final url = '${webApi['domain']}${endPoint['manageAddress']}';
      var request = http.MultipartRequest('PUT', Uri.parse(url));
      var headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $accessToken'
      };
      request.fields.addAll(userBody);
      request.headers.addAll(headers);
      http.StreamedResponse response = await request.send();
      final respStr = await response.stream.bytesToString();
      final responseData = json.decode(respStr);
      if (responseData['success']) {
        List<Address> addresses = [];
        if (responseData['result']['addresses'] != []) {
          responseData['result']['addresses'].forEach((address) {
            addresses.add(Address.jsonToAddress(address));
          });
        }
        UserModal fetchedUser = UserModal(
          id: responseData['result']['_id'],
          fullName: responseData['result']['fullName'],
          addresses: addresses,
          // currentAddress: responseData['result']['currentAddress'] != null
          //     ? Address.jsonToAddress(responseData['result']['currentAddress'])
          //     : null,
          phone: responseData['result']['phone'],
          email: responseData['result']['email'],
          countryCode: user.countryCode,
          userRole: user.userRole,
          dob: DateTime.parse(responseData['result']['dob']),
          gender: responseData['result']['gender'],
          accessToken: accessToken,
          fcmToken: user.fcmToken,
          avatar: responseData['result']['avatar'] == null
              ? ''
              : responseData['result']['avatar'],
          walletBalance: responseData['result']['walletBalance'] ?? 0,
        );
        user = fetchedUser;
        notifyListeners();
        return responseData;
      } else {
        return {
          "success": false,
          "message": "Failed to ${addressUpdate ? 'update' : 'add'} address"
        };
      }
    } catch (e) {
      print(e);
      throw e;
    }
  }

  getCityStateData(String pincode) async {
    try {
      final url = '${webApi['domain']}${endPoint['getStateCity']}';
      var str = json.encode({'pincode': pincode});
      try {
        final response = await http.post(Uri.parse(url),
            body: str, headers: {"Content-Type": "application/json"});
        final responseData = json.decode(response.body);
        if (responseData['success'] &&
            responseData['result'] != null &&
            responseData['result']['city'] != '' &&
            responseData['result']['state'] != '') {
          return responseData['result'];
        } else {
          return null;
        }
      } catch (error) {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  sendOTPtoUser(String mobileNo, {bool business = false}) async {
    final url = '${webApi['domain']}${endPoint['sendOTPtoUser']}';
    var str = json.encode({
      'mobileNo': mobileNo,
    });
    try {
      final response = await http.post(Uri.parse(url),
          body: str, headers: {"Content-Type": "application/json"});
      final responseData = json.decode(response.body);
      return responseData;
    } catch (error) {
      print(error);
      throw error;
    }
  }

  resendOTPtoUser(String mobileNo, String type) async {
    final url = '${webApi['domain']}${endPoint['resendOTPtoUser']}';
    var str = json.encode({
      'mobileNo': mobileNo,
      "type": type,
    });
    try {
      final response = await http.post(Uri.parse(url),
          body: str, headers: {"Content-Type": "application/json"});
      final responseData = json.decode(response.body);
      return responseData['result']['type'];
    } catch (error) {
      print(error);
      throw error;
    }
  }

  verifyOTPofUser(String mobileNo, String otp) async {
    final url = '${webApi['domain']}${endPoint['verifyOTPofUser']}';
    var str = json.encode({
      'mobileNo': mobileNo,
      "otp": otp,
    });
    try {
      final response = await http.post(Uri.parse(url),
          body: str, headers: {"Content-Type": "application/json"});
      final responseData = json.decode(response.body);
      return responseData['result']['type'];
    } catch (error) {
      print(error);
      throw error;
    }
  }

  logout() async {
    // user = null;
    await storage.clear();
    notifyListeners();
    return true;
  }

  setLanguageInStorage(String language) async {
    await storage.ready;
    storage.setItem(
        'language',
        json.encode(
          {"language": language},
        ));
    notifyListeners();
  }

  changeNumberAndSave({required Map body}) async {
    try {
      final url = '${webApi['domain']}${endPoint['changeNumberAndSave']}';

      final response = await RemoteServices.httpRequest(
        method: 'PUT',
        url: url,
        body: body,
        accessToken: user.accessToken,
      );

      if (response['success']) {
        user.phone = response['result']['phone'];
        notifyListeners();
      }

      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to change number'};
    }
  }
}
