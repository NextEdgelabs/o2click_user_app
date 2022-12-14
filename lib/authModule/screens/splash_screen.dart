import 'dart:convert';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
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

  var userDetailString;

  var referralCode = '';
  var referredByUserId = '';

  Map language = {};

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
    Future.delayed(Duration(seconds: 2), _checkForactiveUser);
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    final dH = MediaQuery.of(context).size.height;
    final language = Provider.of<AuthProvider>(context).selectedLanguage;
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
            Container(
                margin: EdgeInsets.symmetric(
                  vertical: width * 0.05,
                  horizontal: width * 0.25,
                ),
                child: Image.asset('assets/images/splash_screen_logo.png')),
            Text('Your Personal Assistant',
                style: Theme.of(context).textTheme.headline1!.copyWith(
                      fontSize: tS * 23,
                      fontWeight: FontWeight.w500,
                    )),
          ],
        ),
      ),
    );
  }
}
