// Auth Module

import 'package:o2click/servicesModule/models/service_request_model.dart';

import '../authModule/model/userModel.dart';
import '../servicesModule/models/service_model.dart';

class OnBoardingScreenArguments {
  final referralCode;
  final referredByUserId;
  OnBoardingScreenArguments(
      {required this.referralCode, required this.referredByUserId});
}

class VerifyOtpScreenArguments {
  final String? mobileNo;
  final String? referralCode;
  final String? referredByUserId;
  final Map<String, dynamic>? otherSignInData;
  final bool hideOptions;
  VerifyOtpScreenArguments({
    this.mobileNo,
    this.referralCode,
    this.referredByUserId,
    this.otherSignInData,
    this.hideOptions = false,
  });
}

class LoginScreenArguments {
  final String? referralCode;
  final bool pop;
  final String? referredByUserId;
  LoginScreenArguments({
    this.referralCode,
    this.referredByUserId,
    this.pop = false,
  });
}

// Service Module

class CreateServiceRequestScreenArguments {
  final Service service;
  CreateServiceRequestScreenArguments({required this.service});
}

class ServiceRequestTileArguments {
  final ServiceRequest serviceRequest;
  final bool fromHomeScreen;
  ServiceRequestTileArguments(
      {required this.serviceRequest, this.fromHomeScreen = false});
}

class ServiceReuqestSummaryScreenArguments {
  final Service service;
  final bool isExpressDelivery;
  final Map<String, String> body;
  final Map<String, String> files;
  ServiceReuqestSummaryScreenArguments(
      {required this.service,
      required this.body,
      required this.isExpressDelivery,
      required this.files});
}

class PaymentScreenArguments {
  final num amount;
  final String rayzorPayId;
  final String rzpOrderId;
  final ServiceRequest serviceRequest;
  final UserModal user;
  PaymentScreenArguments({
    required this.amount,
    required this.rayzorPayId,
    required this.rzpOrderId,
    required this.serviceRequest,
    required this.user,
  });
}

class ViewDocumentsScreenArguments {
  final List documents;
  final String type;
  final bool isLocal;
  ViewDocumentsScreenArguments(
      {required this.documents, required this.type, this.isLocal = false});
}

class ServiceRequestDetailsScreenArguments {
  final ServiceRequest serviceRequest;
  final bool fromHomeScreen;
  ServiceRequestDetailsScreenArguments(
      {required this.serviceRequest, this.fromHomeScreen = false});
}
