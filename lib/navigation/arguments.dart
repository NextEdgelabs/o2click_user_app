// Auth Module

import 'package:o2click/workOrderModule/models/service_request_model.dart';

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

class CreateWorkOrderScreenArguments {
  final Service service;
  CreateWorkOrderScreenArguments({required this.service});
}

class ServiceRequestTileArguments {
  final WorkOrder workOrder;
  final bool fromHomeScreen;
  ServiceRequestTileArguments(
      {required this.workOrder, this.fromHomeScreen = false});
}

class WorkOrderSummaryScreenArguments {
  final Service service;
  final bool isExpressDelivery;
  final Map<String, String> body;
  final Map<String, String> files;
  WorkOrderSummaryScreenArguments(
      {required this.service,
      required this.body,
      required this.isExpressDelivery,
      required this.files});
}

class PaymentScreenArguments {
  final num amount;
  final String rayzorPayId;
  final String rzpOrderId;
  final WorkOrder workOrder;
  final UserModal user;
  PaymentScreenArguments({
    required this.amount,
    required this.rayzorPayId,
    required this.rzpOrderId,
    required this.workOrder,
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

class workOrderDetailsScreenArguments {
  final WorkOrder workOrder;
  final bool fromHomeScreen;
  workOrderDetailsScreenArguments(
      {required this.workOrder, this.fromHomeScreen = false});
}
