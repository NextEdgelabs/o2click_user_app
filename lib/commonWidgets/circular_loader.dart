import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'dart:io' show Platform;

class CircularLoader extends StatelessWidget {
  final double android;
  final double iOS;
  const CircularLoader({required this.android, required this.iOS});
  @override
  Widget build(BuildContext context) {
    return Platform.isIOS
        ? CupertinoActivityIndicator(radius: iOS)
        : SizedBox(
            height: android,
            width: android,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor:
                  AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
            ),
          );
  }
}

Widget circularForButton(double deviceWidth, {Color color = Colors.white}) {
  return Center(
    child: Container(
      height: deviceWidth * 0.05,
      width: deviceWidth * 0.05,
      child: CircularProgressIndicator(
        strokeWidth: 2.3,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    ),
  );
}
