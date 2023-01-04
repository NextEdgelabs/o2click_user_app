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

Widget circularForButton(double width,
    {Color color = Colors.white, double sW = 2.3}) {
  return Center(
    child: Container(
      height: width,
      width: width,
      child: CircularProgressIndicator(
        strokeWidth: sW,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    ),
  );
}

Widget lazyLoader(double dW) {
  return Padding(
    padding: EdgeInsets.only(top: dW * 0.06, bottom: dW * 0.1),
    child: Center(child: CircularLoader(android: dW * 0.07, iOS: 11.0)),
  );
}
