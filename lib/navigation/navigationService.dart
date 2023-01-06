import 'package:flutter/material.dart';
import 'package:o2click/accountModule/screens/edit_profile_screen.dart';
import 'package:o2click/accountModule/screens/faq_answer_screen.dart';
import 'package:o2click/accountModule/screens/faq_screen.dart';
import 'package:o2click/accountModule/screens/help_screen.dart';
import 'package:o2click/accountModule/screens/select_address_screen.dart';
import 'package:o2click/accountModule/screens/select_language_screen.dart';
import 'package:o2click/accountModule/screens/work_orders_screen.dart';
import 'package:o2click/accountModule/screens/settings_screen.dart';
import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/authModule/screens/add_address_screen.dart';
import 'package:o2click/authModule/screens/login_screen.dart';
import 'package:o2click/authModule/screens/on_board_screen.dart';
import 'package:o2click/authModule/screens/personal_info_screen.dart';
import 'package:o2click/authModule/screens/verify_otp_screen.dart';
import 'package:o2click/chatModule/models/message_model.dart';
import 'package:o2click/chatModule/screens/chat_screen.dart';
import 'package:o2click/commonWidgets/loading_screen.dart';
import 'package:o2click/homeModule/screens/homeScreen.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/servicesModule/screens/services_screen.dart';
import 'package:o2click/workOrderModule/screens/invoice_screen.dart';

import '../accountModule/notification_setting_screen.dart';
import '../accountModule/screens/legal_terms_screen.dart';
import '../accountModule/screens/permission_screen.dart';
import '../transactionModule/screens/transaction_detail_screen.dart';
import '../transactionModule/screens/walletScreen.dart';
import '../chatModule/screens/open_media_full_screen.dart';
import '../commonWidgets/btm_nav_bar.dart';
import '../notificationModule/screens/notification_screen.dart';
import '../workOrderModule/models/work_order_model.dart';
import '../workOrderModule/screens/convert_to_express_screen.dart';
import '../workOrderModule/screens/create_work_order_screen.dart';
import '../workOrderModule/screens/done_screen.dart';
import '../workOrderModule/screens/failed_screen.dart';
import '../workOrderModule/screens/payment_screen.dart';
import '../workOrderModule/screens/record_audio_note_screen.dart';
import '../workOrderModule/screens/work_order_details_screen.dart';
import '../workOrderModule/screens/work_order_summary_screen.dart';
import '../workOrderModule/screens/view_documents_screen.dart';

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
      return _getPageRoute(
          OnBoardScreen(args: settings.arguments as OnBoardingScreenArguments));
    case NamedRoute.servicesScreen:
      return _getPageRoute(ServicesScreen());
    case NamedRoute.createServiceRequestScreen:
      return _getPageRoute(CreateWorkOrderScreen(
          args: settings.arguments as CreateWorkOrderScreenArguments));
    case NamedRoute.workOrderSummaryScreen:
      return _getPageRoute(WorkOrderSummaryScreen(
          args: settings.arguments as WorkOrderSummaryScreenArguments));
    case NamedRoute.paymentScreen:
      return _getPageRoute(
          PaymentScreen(args: settings.arguments as PaymentScreenArguments));
    case NamedRoute.viewDocumentsScreen:
      return _getPageRoute(ViewDocumentsScreen(
          args: settings.arguments as ViewDocumentsScreenArguments));
    case NamedRoute.workOrderDetailsScreen:
      return _getPageRoute(WorkOrderDetailsScreen(
          args: settings.arguments as WorkOrderDetailsScreenArguments));
    case NamedRoute.convertToExpressScreen:
      return _getPageRoute(ConvertToExpressScreen(
          args: settings.arguments as ConvertToExpressScreenArguments));
    case NamedRoute.editProfileScreen:
      return _getPageRoute(EditProfileScreen());
    case NamedRoute.serviceOrdersScreen:
      return _getPageRoute(WorkOrdersScreen());
    case NamedRoute.walletScreen:
      return _getPageRoute(WalletScreen());
    case NamedRoute.selectAddressScreen:
      return _getPageRoute(SelectAddressScreen());
    case NamedRoute.selectLanguageScreen:
      return _getPageRoute(SelectLanguageScreen(
          args: settings.arguments as SelectLanguageScreenArguments));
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
          ChatScreen(chatRoomId: settings.arguments as String));
    case NamedRoute.openMediaFullScreen:
      return _getPageRoute(
          OpenMediaFullScreen(message: settings.arguments as Message));
    case NamedRoute.addAddressScreen:
      return _getPageRoute(AddAddressScreen(
        addressToUpdate:
            settings.arguments != null ? settings.arguments as Address : null,
      ));
    case NamedRoute.invoiceScreen:
      return _getPageRoute(
          InvoiceScreen(workOrder: settings.arguments as WorkOrder));
    case NamedRoute.doneScreen:
      return _getPageRoute(DoneScreen(
          args: settings.arguments == null
              ? null
              : settings.arguments as DoneScreenArguments?));
    case NamedRoute.failScreen:
      return _getPageRoute(FailedScreen());
    case NamedRoute.transactionDetailScreen:
      return _getPageRoute(
          TransactionDetailScreen(t_id: settings.arguments as String));
    case NamedRoute.loadingScreen:
      return _getPageRoute(
          LoadingScreen(args: settings.arguments as LoadingScreenArguments));
    // case NamedRoute.editMobileNumberScreen:
    //   return _getPageRoute(EditMobileNumberScreen());
    default:
      return _getPageRoute(HomeScreen());
  }
}

PageRoute _getPageRoute(Widget screen) {
  return MaterialPageRoute(builder: (context) => screen);
}
