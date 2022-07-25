import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:provider/provider.dart';

import '../../authModule/screens/login_screen.dart';
import '../../commonWidgets/raised_button.dart';
import '../../fontSizes.dart';
import '../../navigation/navigators.dart';
import '../../navigation/routes.dart';
import '../providers/authProvider.dart';

class OnBoardScreen extends StatefulWidget {
  final OnBoardingScreenArguments args;

  const OnBoardScreen({Key? key, required this.args}) : super(key: key);
  @override
  _OnBoardScreenState createState() => _OnBoardScreenState();
}

class _OnBoardScreenState extends State<OnBoardScreen> {
  @override
  Widget build(BuildContext context) {
    final deviceHeight = MediaQuery.of(context).size.height;
    final deviceWidth = MediaQuery.of(context).size.width;
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    final language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              alignment: Alignment.center,
              margin: EdgeInsets.only(bottom: deviceWidth * 0.15),
              child: Image.asset(
                'assets/images/get_started_image.png',
                fit: BoxFit.cover,
                width: deviceWidth * 0.8,
              ),
            ),
            Container(
              margin: EdgeInsets.only(
                  bottom: deviceWidth * 0.06,
                  left: deviceWidth * 0.05,
                  right: deviceWidth * 0.05),
              child: Column(
                // crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.05),
                    child: Text(
                      language['welcome'],
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                          fontSize: textScaleFactor * headline24,
                          color: Colors.black),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.1),
                    child: Text(
                      language['appDescription'],
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headline3!.copyWith(
                          fontSize: textScaleFactor * headline16,
                          fontWeight: FontWeight.w400),
                    ),
                  ),
                  SizedBox(height: deviceWidth * 0.2),
                  buildRaisedButton(
                    deviceWidth,
                    deviceWidth * 0.12,
                    () {
                      push(context, NamedRoute.loginScreen,
                          arguments: LoginScreenArguments());
                    },
                    Text(
                      language['getStarted'],
                      style: Theme.of(context).textTheme.headline2?.copyWith(
                            fontSize: textScaleFactor * 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: .50,
                            color: Colors.white,
                          ),
                    ),
                    TargetPlatform.android,
                    Theme.of(context).primaryColor,
                    10,
                  ),
                  SizedBox(height: deviceWidth * 0.06),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
