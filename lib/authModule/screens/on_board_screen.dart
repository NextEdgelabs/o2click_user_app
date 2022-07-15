import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';

import '../../authModule/screens/login_screen.dart';
import '../../commonWidgets/raised_button.dart';
import '../../fontSizes.dart';

class OnBoardScreen extends StatefulWidget {
  final referralCode;
  final referredByUserId;

  const OnBoardScreen(this.referralCode, this.referredByUserId, {Key? key})
      : super(key: key);
  @override
  _OnBoardScreenState createState() => _OnBoardScreenState();
}

class _OnBoardScreenState extends State<OnBoardScreen> {
  @override
  Widget build(BuildContext context) {
    final deviceHeight = MediaQuery.of(context).size.height;
    final deviceWidth = MediaQuery.of(context).size.width;
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Container(
              alignment: Alignment.center,
              margin: EdgeInsets.only(bottom: deviceWidth * 0.3),
              child: Image.asset(
                'assets/images/cab.png',
                fit: BoxFit.cover,
                width: deviceWidth * 0.7,
                // height: deviceHeight,
                // width: deviceWidth,
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(
                  vertical: deviceWidth * 0.1, horizontal: deviceWidth * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.05),
                    child: Text(
                      "Get Started",
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                          fontSize: textScaleFactor * headline14,
                          color: Colors.black38),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.1),
                    child: Text(
                      "Register Your Cab on\nLook My Cab",
                      style: Theme.of(context)
                          .textTheme
                          .headline3!
                          .copyWith(fontSize: textScaleFactor * headline24),
                    ),
                  ),
                  buildRaisedButton(
                    deviceWidth,
                    deviceWidth * 0.12,
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    Text(
                      'Get Started',
                      style: Theme.of(context).textTheme.headline2?.copyWith(
                            fontSize: textScaleFactor * 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: .50,
                            color: Colors.white,
                          ),
                    ),
                    TargetPlatform.android,
                    Theme.of(context).primaryColor,
                    30,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
