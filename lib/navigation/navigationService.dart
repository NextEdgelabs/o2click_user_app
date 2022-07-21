import 'package:flutter/material.dart';
import 'package:o2click/accountModule/screens/edit_profile_screen.dart';
import 'package:o2click/accountModule/screens/service_status_screen.dart';
import 'package:o2click/authModule/screens/login_screen.dart';
import 'package:o2click/authModule/screens/on_board_screen.dart';
import 'package:o2click/authModule/screens/personal_info_screen.dart';
import 'package:o2click/authModule/screens/verify_otp_screen.dart';
import 'package:o2click/homeModule/screens/homeScreen.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/servicesModule/screens/create_service_request_screen.dart';
import 'package:o2click/servicesModule/screens/done_screen.dart';
import 'package:o2click/servicesModule/screens/payment_screen.dart';
import 'package:o2click/servicesModule/screens/service_request_details_screen.dart';
import 'package:o2click/servicesModule/screens/services_screen.dart';
import 'package:o2click/servicesModule/screens/view_documents_screen.dart';

import '../commonWidgets/btm_nav_bar.dart';
import '../servicesModule/screens/service_request_summary_screen.dart';

Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case NamedRoute.loginScreen:
      return _getPageRoute(
          LoginScreen(args: settings.arguments as LoginScreenArguments));
    case NamedRoute.verifyOtpScreen:
      return _getPageRoute(VerifyOtpScreen(
          args: settings.arguments as VerifyOtpScreenArguments));
    case NamedRoute.personalInfoScreen:
      return _getPageRoute(
          PersonalInfoScreen(mobileNumber: settings.arguments as String));
    case NamedRoute.bottomNavBarScreen:
      return _getPageRoute(BottomNavBar());
    case NamedRoute.homeScreen:
      return _getPageRoute(HomeScreen());
    case NamedRoute.onBoardingScreen:
      return _getPageRoute(OnBoardScreen(
        args: settings.arguments as OnBoardingScreenArguments,
      ));
    case NamedRoute.servicesScreen:
      return _getPageRoute(ServicesScreen());
    case NamedRoute.createServiceRequestScreen:
      return _getPageRoute(CreateServiceRequestScreen(
          args: settings.arguments as CreateServiceRequestScreenArguments));
    case NamedRoute.serviceRequestSummaryScreen:
      return _getPageRoute(ServiceReuqestSummaryScreen(
          args: settings.arguments as ServiceReuqestSummaryScreenArguments));
    case NamedRoute.paymentScreen:
      return _getPageRoute(
          PaymentScreen(args: settings.arguments as PaymentScreenArguments));
    case NamedRoute.viewDocumentsScreen:
      return _getPageRoute(ViewDocumentsScreen(
          args: settings.arguments as ViewDocumentsScreenArguments));
    case NamedRoute.serivceRequestDetailsScreen:
      return _getPageRoute(ServiceRequestDetailsScreen(
          args: settings.arguments as ServiceRequestDetailsScreenArguments));
    case NamedRoute.editProfileScreen:
      return _getPageRoute(EditProfileScreen());
    case NamedRoute.serviceStatusScreen:
      return _getPageRoute(ServiceStatusScreen());
    case NamedRoute.doneScreen:
      return _getPageRoute(DoneScreen());
    default:
      return _getPageRoute(HomeScreen());
  }
}

PageRoute _getPageRoute(Widget screen) {
  return MaterialPageRoute(builder: (context) => screen);
}
