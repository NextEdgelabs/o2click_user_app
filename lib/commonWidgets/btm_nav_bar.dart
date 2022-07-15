import '../../main.dart';

import 'dialog_Box.dart';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:localstorage/localstorage.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../commonWidgets/localNotificationService.dart';

import '../../accountModule/screens/more.dart';
import '../homeModule/screens/homeScreen.dart';

class BottomNavBar extends StatefulWidget {
  final index;
  final accessToken;
  BottomNavBar({this.index, this.accessToken});
  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends State<BottomNavBar> {
  final LocalStorage storage = new LocalStorage('O2CLICK');

  int _currentIndex = 0;

  bool isLoading = true;

  final unselectedColor = Color(0xFF969698);

  void onTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.index != null ? widget.index : 0;

    if (widget.accessToken != null) {
      getUserDetails();
    } else {
      setState(() {
        isLoading = false;
      });
    }
    LocalNotificationService.initialize(
        navigatorKey.currentContext!, handleNotificationClick);
    FirebaseMessaging.onBackgroundMessage(
        (RemoteMessage message) => handleNotificationClick(message));
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        message.data['notificationId'] = message.messageId;
        handleNotificationClick(message.data);
        print(message.notification?.title);
        print(message.notification);
      }
    });

    FirebaseMessaging.onMessage.listen((message) {
      if (message.notification != null) {
        message.data['notificationId'] = message.messageId;
        LocalNotificationService.display(message);
        print(message.notification?.title);
        print(message.notification);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      if (message.notification != null) {
        message.data['notificationId'] = message.messageId;
        handleNotificationClick(message.data);
        print(message.notification?.title);
        print(message.notification);
      }
    });
    awaitStoreReady();
  }

  awaitStoreReady() async {
    await storage.ready;
  }

  getUserDetails() async {
    final phoneNumber =
        Provider.of<AuthProvider>(context, listen: false).user.phone;
    await Provider.of<AuthProvider>(context, listen: false)
        .isUserExists(phone: phoneNumber.toString());
    setState(() {
      isLoading = false;
    });
  }

  String? notificationId;
  handleNotificationClick(data) async {
    final notificationIdString = storage.getItem('fcmNotificationIds');
    if (notificationIdString != null) {
      notificationId = json.decode(notificationIdString);
      if (notificationId == data['notificationId']) {
        return;
      }
    }
    storage.setItem('fcmNotificationIds', json.encode(data['notificationId']));
    switch (data['type']) {
      case 'case 1':
        break;
      case 'case 2':
        break;
    }
  }

  Future<bool> _willPopCallback() async {
    customDialogBox(
      okBtnPress: () {
        SystemChannels.platform.invokeMethod('SystemNavigator.pop');
        return true;
      },
      cancelBtnPress: () {
        Navigator.of(context).pop();
        return true;
      },
      context: context,
      title: 'Alert!',
      titleStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
      content: 'Do you wish to exit?',
      okBtnText: 'Yes',
      cancelBtnText: 'No',
      cancelBtnStyle: TextStyle(color: Colors.blue),
    );

    return true;
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deviceWidth = MediaQuery.of(context).size.width;
    final deviceHeight = MediaQuery.of(context).size.height;

    final List<Widget> _children = [
      HomeScreen(),
      MoreScreen(),
    ];
    return WillPopScope(
      onWillPop: _willPopCallback,
      child: Scaffold(
        body: isLoading
            ? Container(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                    ],
                  ),
                ),
              )
            : _children[_currentIndex],
        bottomNavigationBar: Container(
          // height: Platform.isIOS && deviceHeight > 890
          //     ? deviceWidth * 0.23
          //     : deviceWidth * 0.165,
          height: Platform.isIOS ? null : deviceWidth * 0.165,
          child: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: Offset(0, -1),
                    blurRadius: 2,
                    spreadRadius: 2)
              ],
              border: Border.all(
                  width: 0, style: BorderStyle.none, color: Colors.transparent),
              color: Colors.white,
            ),
            child: BottomNavigationBar(
              elevation: 10,
              currentIndex: _currentIndex,
              onTap: onTapped,
              selectedLabelStyle: TextStyle(
                color: Color(0xff0152BA),
                fontWeight: FontWeight.w400,
                fontSize: deviceWidth * 0.035,
              ),
              unselectedLabelStyle: TextStyle(
                color: Color(0xffAAAAAA),
              ),
              selectedFontSize: deviceWidth * 0.035,
              unselectedFontSize: deviceWidth * 0.035,
              selectedItemColor: Color(0xff0152BA),
              items: [
                BottomNavigationBarItem(
                  icon: Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.01),
                    child: SvgPicture.asset(
                      'assets/svg_images/Home.svg',
                      height: 18,
                      width: 18,
                      color: _currentIndex == 0
                          ? Color(0xff0152BA)
                          : Color(0xffAAAAAA),
                    ),
                  ),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.01),
                    child: SvgPicture.asset(
                      'assets/svg_images/notification.svg',
                      height: 18,
                      width: 18,
                      color: _currentIndex == 1
                          ? Color(0xff0152BA)
                          : Color(0xffAAAAAA),
                    ),
                  ),
                  label: 'Notifications',
                ),
                BottomNavigationBarItem(
                  icon: Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.01),
                    child: SvgPicture.asset(
                      'assets/svg_images/more.svg',
                      height: 18,
                      width: 18,
                      color: _currentIndex == 2
                          ? Color(0xff0152BA)
                          : Color(0xffAAAAAA),
                    ),
                  ),
                  label: 'More',
                ),
              ],
            ),
          ),
          //   ],
          // ),
        ),
      ),
    );
  }
}
