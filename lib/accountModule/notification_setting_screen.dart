import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:o2click/common_widgets.dart';

class NotificationSettingScreen extends StatefulWidget {
  const NotificationSettingScreen({Key? key}) : super(key: key);

  @override
  State<NotificationSettingScreen> createState() =>
      _NotificationSettingScreenState();
}

class _NotificationSettingScreenState extends State<NotificationSettingScreen> {
  bool serviceStatusAlert = false;

  toggleServiceStatusAlert(bool status) {
    setState(() {
      serviceStatusAlert = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dW = MediaQuery.of(context).size.width;
    final dH = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(context: context, text: 'Notifications'),
      body: Container(
          // height: dH,
          padding: EdgeInsets.symmetric(
            horizontal: dW * 0.04,
            vertical: dW * 0.04,
          ),
          child: switchTiles(
              context: context,
              dW: dW,
              switchName: 'Service Status Alert',
              switchBool: serviceStatusAlert,
              toggleFunction: toggleServiceStatusAlert)),
    );
  }
}
