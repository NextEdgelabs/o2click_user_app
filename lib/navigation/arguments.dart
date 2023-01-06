// Auth Module

import 'package:o2click/workOrderModule/models/work_order_model.dart';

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
  final bool changeNumber;
  VerifyOtpScreenArguments({
    this.mobileNo,
    this.referralCode,
    this.referredByUserId,
    this.otherSignInData,
    this.hideOptions = false,
    this.changeNumber = false,
  });
}

class LoginScreenArguments {
  final String? referralCode;
  final bool pop;
  final String? referredByUserId;
  final bool changeNumber;
  LoginScreenArguments({
    this.referralCode,
    this.referredByUserId,
    this.pop = false,
    this.changeNumber = false,
  });
}

// Service Module

class CreateWorkOrderScreenArguments {
  final Service service;
  CreateWorkOrderScreenArguments({required this.service});
}

class WorkOrderTileArguments {
  final WorkOrder workOrder;
  final String from;
  WorkOrderTileArguments({required this.workOrder, required this.from});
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
  final bool convertToExpress;
  final UserModal user;
  PaymentScreenArguments({
    required this.amount,
    required this.rayzorPayId,
    required this.rzpOrderId,
    this.convertToExpress = false,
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

class WorkOrderDetailsScreenArguments {
  final WorkOrder workOrder;
  final String from;
  WorkOrderDetailsScreenArguments(
      {required this.workOrder, required this.from});
}

class LoadingScreenArguments {
  final String feature;
  final String featureId;
  LoadingScreenArguments({required this.feature, required this.featureId});
}

class SelectLanguageScreenArguments {
  final bool fromOnboarding;
  final referralCode;
  final referredByUserId;
  SelectLanguageScreenArguments({
    this.fromOnboarding = false,
    this.referralCode,
    this.referredByUserId,
  });
}

class ConvertToExpressScreenArguments {
  final WorkOrder workOrder;
  ConvertToExpressScreenArguments({required this.workOrder});
}

class DoneScreenArguments {
  final String message;
  DoneScreenArguments({this.message = ''});
}
