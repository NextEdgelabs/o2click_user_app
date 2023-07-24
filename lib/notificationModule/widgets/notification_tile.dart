// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/fontSizes.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/notificationModule/models/notification.dart';
import 'package:o2click/notificationModule/providers/notificationProvider.dart';
import 'package:provider/provider.dart';

import '../../chatModule/screens/chat_screen.dart';
import '../../common_widgets.dart';
import '../../main.dart';
import '../../navigation/arguments.dart';

class NotificationTile extends StatefulWidget {
  final Notifications notification;

  NotificationTile({required this.notification});

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;

  onNotificationTap() async {
    // if (widget.notification.type == 'Message') {
    //   push(context, NamedRoute.chatScreen,
    //       arguments: widget.notification.featureId);
    // }

    Provider.of<NotificationProvider>(context, listen: false).updateViewState(
        notificationId: widget.notification.id,
        accessToken:
            Provider.of<AuthProvider>(context, listen: false).user.accessToken);

    switch (widget.notification.type) {
      case 'Signup':
        pushAndRemoveUntil(context, NamedRoute.bottomNavBarScreen);
        break;

      case 'Message':
        push(context, NamedRoute.chatScreen,
            arguments: widget.notification.featureId);
        break;

      case 'Transaction':
        push(context, NamedRoute.walletScreen);
        break;

      case 'Order':
        push(context, NamedRoute.loadingScreen,
            arguments: LoadingScreenArguments(
                feature: widget.notification.type,
                featureId: widget.notification.featureId));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return GestureDetector(
      onTap: onNotificationTap,
      child: Container(
        width: dW,
        decoration: BoxDecoration(
            color: widget.notification.isViewed
                ? Colors.transparent
                : Theme.of(context).primaryColor.withOpacity(0.1),
            border: Border(
                bottom:
                    BorderSide(color: Colors.grey.withOpacity(0.2), width: 1))),
        padding: EdgeInsets.only(
            left: dW * 0.05,
            right: dW * 0.05,
            top: dW * 0.04,
            bottom: dW * 0.025),
        child: Row(
          children: [
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // getProfilePic(
                  //     context: context,
                  //     name: widget.notification.senderName!,
                  //     avatar: widget.notification.avatar,
                  //     fontSize: tS * headline16,
                  //     radius: dW * 0.1,
                  //     tS: tS),
                  Container(
                    width: dW * 0.7,
                    padding: EdgeInsets.only(left: dW * 0.01),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.notification.title,
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline14,
                                    )),
                        if (widget.notification.body != '')
                          Column(
                            children: [
                              SizedBox(height: dW * 0.01),
                              Text(widget.notification.body,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w400,
                                        fontSize: tS * 13,
                                      )),
                            ],
                          ),
                        SizedBox(height: dW * 0.015),
                        Text(
                            "${DateFormat('dd MMM, yyyy').format(widget.notification.createdAt)}, ${DateFormat.jm().format(widget.notification.createdAt)}",
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black.withOpacity(0.5),
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * 11,
                                    )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (!widget.notification.isViewed)
              Padding(
                padding: EdgeInsets.only(bottom: dW * 0.06, left: dW * 0.04),
                child: Container(
                  height: 8,
                  width: 8,
                  decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle),
                ),
              )
          ],
        ),
      ),
    );
  }
}
