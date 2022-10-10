import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/notificationModule/models/notification.dart';
import 'package:o2click/notificationModule/providers/notificationProvider.dart';
import 'package:o2click/notificationModule/widgets/notification_tile.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/empty_widget.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({Key? key}) : super(key: key);

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isFetching = false;
  List<Notifications> notifications = [];
  bool isLazyLoading = false;
  ScrollController _scrollController = ScrollController();

  lazyLoad() async {
    if (_scrollController.position.extentAfter == 0) {
      setState(() {
        isLazyLoading = true;
      });
      final user = Provider.of<AuthProvider>(context, listen: false).user;

      final response =
          await Provider.of<NotificationProvider>(context, listen: false)
              .fetchUserNotifcation(accessToken: user.accessToken);
      setState(() {
        isLazyLoading = false;
      });
    }
  }

  bool _handleScrollNotification(ScrollEndNotification notification) {
    if (_scrollController.position.atEdge) {
      lazyLoad();
    }
    return false;
  }

  fetchUserNotifcation() async {
    setState(() {
      isFetching = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;

    final response =
        await Provider.of<NotificationProvider>(context, listen: false)
            .fetchUserNotifcation(
                accessToken: user.accessToken, isInitialFetch: true);
    if (response['success']) {
    } else {
      showSnackbar(response['message'], Colors.red);
    }

    setState(() {
      isFetching = false;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchUserNotifcation();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    notifications = Provider.of<NotificationProvider>(context).notifications;
    final language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: customAppBar(context: context, text: language['notifications']),
        body: isFetching
            ? Container(
                width: dW,
                height: dH,
                child: Center(
                    child: CircularLoader(android: dW * 0.07, iOS: dW * 0.03)))
            : notifications.isEmpty
                ? Container(
                    width: dW,
                    height: dH,
                    child: Padding(
                        padding: EdgeInsets.only(top: dH * 0.2),
                        child: EmptyWidget(
                            imageAsset: 'assets/images/empty_notification.png',
                            text: 'You don\'t have any other notification')))
                : Stack(
                    alignment: AlignmentDirectional.bottomCenter,
                    children: [
                      Container(
                        width: dW,
                        height: dH,
                        child: NotificationListener<ScrollEndNotification>(
                          onNotification: _handleScrollNotification,
                          child: SingleChildScrollView(
                            controller: _scrollController,
                            physics: BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics()),
                            child: Column(
                              children: [
                                ...notifications
                                    .map((noti) =>
                                        NotificationTile(notification: noti))
                                    .toList()
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (isLazyLoading)
                        CircularLoader(android: dW * 0.05, iOS: dW * 0.02)
                    ],
                  ));
  }
}
