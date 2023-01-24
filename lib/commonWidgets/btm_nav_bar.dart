import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/transactionModule/screens/walletScreen.dart';
import 'package:o2click/workOrderModule/screens/work_order_details_screen.dart';

import '../../main.dart';

import '../accountModule/screens/more_screen.dart';
import '../chatModule/screens/chat_screen.dart';
import '../navigation/navigators.dart';
import '../navigation/routes.dart';
import '../workOrderModule/providers/work_order_provider.dart';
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

import '../homeModule/screens/homeScreen.dart';
import 'loading_screen.dart';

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
  Map language = {};
  late UserModal user;

  String? notificationId;
  final unselectedColor = Color(0xFF969698);

  void onTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();

    user = Provider.of<AuthProvider>(context, listen: false).user;
    _currentIndex = widget.index != null ? widget.index : 0;
    getTaxData();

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
      }
    });

    FirebaseMessaging.onMessage.listen((message) async {
      if (message.notification != null) {
        message.data['notificationId'] = message.messageId;

        if (message.data['type'] == 'Order') {
          await Provider.of<WorkOrderProvider>(context, listen: false)
              .fetchSingleWorkOrderById(
                  orderId: message.data['featureId'],
                  accessToken: user.accessToken);
        }

        LocalNotificationService.display(message);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      if (message.notification != null) {
        message.data['notificationId'] = message.messageId;
        handleNotificationClick(message.data);
      }
    });
    awaitStoreReady();
  }

  awaitStoreReady() async {
    await storage.ready;
  }

  getTaxData() async {
    await Provider.of<AuthProvider>(context, listen: false).getAppConfig("Tax");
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
      case 'Signup':
        pushAndRemoveUntil(context, NamedRoute.bottomNavBarScreen);
        break;

      case 'Message':
        push(context, NamedRoute.chatScreen, arguments: data['featureId']);
        break;

      case 'Transaction':
        push(context, NamedRoute.walletScreen);
        break;

      case 'Order':
        push(context, NamedRoute.loadingScreen,
            arguments: LoadingScreenArguments(
                feature: data['type'], featureId: data['featureId']));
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
      title: language['alert'],
      titleStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
      content: language['wantToExit'],
      okBtnText: language['yes'],
      cancelBtnText: language['no'],
      cancelBtnStyle: TextStyle(color: Colors.blue),
    );

    return true;
  }

  bottomNavigationBarItem(
      {required String label,
      required String selectedSvgIcon,
      required String unselectedSvgIcon,
      required Color selectedColor,
      required Color unselectedColor,
      required int index}) {
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    bool isSelected = index == _currentIndex;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Container(
          color: Colors.transparent,
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.symmetric(horizontal: dW * 0.13),
                decoration: BoxDecoration(
                    color: isSelected ? selectedColor : Colors.transparent,
                    borderRadius: BorderRadius.circular(50)),
                height: 5,
              ),
              Container(
                margin: EdgeInsets.only(top: dW * 0.04),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                        isSelected ? selectedSvgIcon : unselectedSvgIcon,
                        color: isSelected ? selectedColor : unselectedColor,
                        height: dW * 0.06),
                    Padding(
                      padding: EdgeInsets.only(left: dW * 0.03),
                      child: Text(label,
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: isSelected
                                        ? selectedColor
                                        : unselectedColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: tS * 16,
                                  )),
                    )
                  ],
                ),
              ),
            ],
          )),
    );
  }

  final List<Widget> _children = [
    HomeScreen(),
    MoreScreen(),
  ];

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final deviceWidth = MediaQuery.of(context).size.width;
    final deviceHeight = MediaQuery.of(context).size.height;
    language = Provider.of<AuthProvider>(context).selectedLanguage;
    user = Provider.of<AuthProvider>(context).user;

    return WillPopScope(
      onWillPop: _willPopCallback,
      child: Scaffold(
        body: isLoading
            ? Container(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            : _children[_currentIndex],
        bottomNavigationBar: Container(
          height: Platform.isIOS && deviceHeight > 890
              ? deviceWidth * 0.19
              : deviceWidth * 0.165,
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
                    width: 0,
                    style: BorderStyle.none,
                    color: Colors.transparent),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  Expanded(
                      child: bottomNavigationBarItem(
                          label: language['home'],
                          selectedSvgIcon:
                              'assets/svgIcons/home_screen_icon.svg',
                          unselectedSvgIcon:
                              'assets/svgIcons/home_unselected_icon.svg',
                          selectedColor: Theme.of(context).primaryColor,
                          unselectedColor: unselectedColor,
                          index: 0)),
                  Container(
                      margin: EdgeInsets.symmetric(vertical: 10),
                      width: 1.5,
                      color: Theme.of(context).primaryColor.withOpacity(0.2)),
                  Expanded(
                      child: bottomNavigationBarItem(
                          label: language['more'],
                          selectedSvgIcon:
                              'assets/svgIcons/more_selected_icon.svg',
                          unselectedSvgIcon:
                              'assets/svgIcons/more_screen_icon.svg',
                          selectedColor: Theme.of(context).primaryColor,
                          unselectedColor: unselectedColor,
                          index: 1))
                ],
              )),
          //   ],
          // ),
        ),
      ),
    );
  }
}
