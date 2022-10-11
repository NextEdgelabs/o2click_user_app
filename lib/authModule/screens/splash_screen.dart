import 'dart:convert';

import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import '../../homeModule/screens/homeScreen.dart';

import 'on_board_screen.dart';
import 'package:flutter/material.dart';
import '../../authModule/providers/authProvider.dart';
import 'package:localstorage/localstorage.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final LocalStorage storage = LocalStorage('O2CLICK');
  bool isLoggedOut = true;
  bool _seen = false;
  var userDetailString;

  var referralCode = '';
  var referredByUserId = '';

  // initDynamicLinks() async {
  //   final PendingDynamicLinkData? data =
  //       await FirebaseDynamicLinks.instance.getInitialLink();
  //   final Uri? deepLink = data?.link;

  //   if (deepLink != null) {
  //     final queryParams = deepLink.queryParameters;
  //     if (queryParams.length > 0) {
  //       referralCode = queryParams["referralCode"]!;
  //       referredByUserId = queryParams["referredByUserId"]!;
  //       // verify the username is parsed correctly
  //       print("My Article Id  is: $referralCode");
  //       print("Deep link path  is: ${deepLink.path}");
  //     }
  //   }
  // }

  // getAppConfig() async {
  //   var result = await Provider.of<AuthProvider>(context, listen: false).getAppConfig();
  //   if (result != null) {
  //     await storage.setItem(
  //         'supportContacts',
  //         json.encode({
  //           'appName': result['App Name'],
  //           'phone': result['phone'],
  //           'email': result['email'],
  //         }));
  //   }
  // }

  getFreshChatConfig() async {
    var result = await Provider.of<AuthProvider>(context, listen: false)
        .getFreshChatConfig();
    if (result != null) {
      var detail = {
        'FreshChat appID': '',
        'FreshChat appKey': '',
        'FreshChat domain': ''
      };
      result.forEach((val) {
        if (val['type'] == 'FreshChat appID') {
          detail['FreshChat appID'] = val['value'];
        } else if (val['type'] == 'FreshChat appKey') {
          detail['FreshChat appKey'] = val['value'];
        } else {
          detail['FreshChat domain'] = val['value'];
        }
      });
      await storage.setItem('freshChatDetail', json.encode(detail));
    }
  }

  goToSelectLanguageScreen() {
    pushAndRemoveUntil(context, NamedRoute.selectLanguageScreen,
        arguments: SelectLanguageScreenArguments(
          fromOnboarding: true,
          referralCode: referralCode,
          referredByUserId: referredByUserId,
        ));
  }

  _checkForactiveUser() async {
    await storage.ready;
    final accessTokenString = storage.getItem('accessToken');
    final response = await getLanguage();
    // final data =
    //     await Provider.of<AuthProvider>(context, listen: false).getAppConfig("Banner");
    // Provider.of<AuthProvider>(context, listen: false).bannerImages = data['images'];
    if (accessTokenString != null) {
      var accessToken = json.decode(accessTokenString);
      if (accessToken != null) {
        final user = await Provider.of<AuthProvider>(context, listen: false)
            .isUserExists(phone: accessToken['phone']);

        if (user['message'] != "New User" && response['success']) {
          pushAndRemoveUntil(context, NamedRoute.bottomNavBarScreen);
        } else {
          goToSelectLanguageScreen();
        }
      } else {
        goToSelectLanguageScreen();
      }
    } else {
      goToSelectLanguageScreen();
    }
  }

  getLanguage() async {
    await storage.ready;
    var languageMap = storage.getItem('language');
    String language = 'English';

    if (languageMap != null) {
      languageMap = json.decode(languageMap);
      language = languageMap['language'];
    } else {
      Provider.of<AuthProvider>(context, listen: false)
          .setLanguageInStorage(language);
    }

    final response = await Provider.of<AuthProvider>(context, listen: false)
        .getAppConfig('Customer-' + language);

    return response;
  }

  @override
  void initState() {
    myInit();
    super.initState();
  }

  myInit() async {
    await _checkForactiveUser();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      body: Container(
        alignment: Alignment.center,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // SvgPicture.asset(
            //   'assets/svgIcons/taxi_driver.svg',
            //   width: width,
            //   fit: BoxFit.cover,
            //   height: width * 0.3,
            // ),
            Container(
                margin: EdgeInsets.symmetric(vertical: width * 0.05),
                child: Text(
                  'O2 Click',
                  style: Theme.of(context)
                      .textTheme
                      .headline5!
                      .copyWith(color: Theme.of(context).primaryColor),
                ))
          ],
        ),
      ),
    );
  }
}
