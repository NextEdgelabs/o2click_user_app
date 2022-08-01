import 'package:flutter/material.dart';
import 'package:o2click/accountModule/screens/edit_profile_screen.dart';
import 'package:o2click/accountModule/screens/faq_answer_screen.dart';
import 'package:o2click/accountModule/screens/faq_screen.dart';
import 'package:o2click/accountModule/screens/help_screen.dart';
import 'package:o2click/accountModule/screens/select_address_screen.dart';
import 'package:o2click/accountModule/screens/select_language_screen.dart';
import 'package:o2click/accountModule/screens/service_status_screen.dart';
import 'package:o2click/accountModule/screens/settings_screen.dart';
import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/authModule/screens/add_address_screen.dart';
import 'package:o2click/authModule/screens/login_screen.dart';
import 'package:o2click/authModule/screens/on_board_screen.dart';
import 'package:o2click/authModule/screens/personal_info_screen.dart';
import 'package:o2click/authModule/screens/verify_otp_screen.dart';
import 'package:o2click/chatModule/models/message_model.dart';
import 'package:o2click/chatModule/screens/chat_screen.dart';
import 'package:o2click/homeModule/screens/homeScreen.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/servicesModule/models/service_request_model.dart';
import 'package:o2click/servicesModule/screens/create_service_request_screen.dart';
import 'package:o2click/servicesModule/screens/done_screen.dart';
import 'package:o2click/servicesModule/screens/payment_screen.dart';
import 'package:o2click/servicesModule/screens/record_audio_note_screen.dart';
import 'package:o2click/servicesModule/screens/service_request_details_screen.dart';
import 'package:o2click/servicesModule/screens/services_screen.dart';
import 'package:o2click/servicesModule/screens/view_documents_screen.dart';

import '../accountModule/notification_setting_screen.dart';
import '../accountModule/screens/legal_terms_screen.dart';
import '../accountModule/screens/permission_screen.dart';
import '../chatModule/screens/open_media_full_screen.dart';
import '../commonWidgets/btm_nav_bar.dart';
import '../notificationModule/screens/notification_screen.dart';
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
    case NamedRoute.selectAddressScreen:
      return _getPageRoute(SelectAddressScreen());
    case NamedRoute.selectLanguageScreen:
      return _getPageRoute(SelectLanguageScreen());
    case NamedRoute.settingsScreen:
      return _getPageRoute(SettingsScreen());
    case NamedRoute.helpScreen:
      return _getPageRoute(HelpScreen());
    case NamedRoute.legalTermsScreen:
      return _getPageRoute(LegalTermsScreen());
    case NamedRoute.notificationSettingScreen:
      return _getPageRoute(NotificationSettingScreen());
    case NamedRoute.notificationScreen:
      return _getPageRoute(NotificationScreen());
    case NamedRoute.recordAudioNoteScreen:
      return _getPageRoute(
          RecordAudioNoteScreen(index: settings.arguments as int));
    case NamedRoute.permissionScreen:
      return _getPageRoute(PermissionScreen());
    case NamedRoute.faqScreen:
      return _getPageRoute(FAQScreen());
    case NamedRoute.faqAnswerScreen:
      return _getPageRoute(
          FAQAnserScreen(faq: settings.arguments as FAQQuestion));
    case NamedRoute.chatScreen:
      return _getPageRoute(
          ChatScreen(serviceRequest: settings.arguments as ServiceRequest));
    case NamedRoute.openMediaFullScreen:
      return _getPageRoute(
          OpenMediaFullScreen(message: settings.arguments as Message));
    case NamedRoute.addAddressScreen:
      return _getPageRoute(AddAddressScreen(
        addressToUpdate:
            settings.arguments != null ? settings.arguments as Address : null,
      ));
    case NamedRoute.doneScreen:
      return _getPageRoute(DoneScreen());
    default:
      return _getPageRoute(HomeScreen());
  }
}

PageRoute _getPageRoute(Widget screen) {
  return MaterialPageRoute(builder: (context) => screen);
}
