// ignore_for_file: must_be_immutable
import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../authModule/providers/authProvider.dart';
import 'custom_button.dart';

class BottomAlignedWidget extends StatelessWidget {
  final double dW;
  final double dH;
  final Widget? child;
  final Function onPressed;
  final bool isLoading;
  final String buttonText;
  final double keyBoardHeight;
  final Color bkgColor;

  BottomAlignedWidget({
    required this.dW,
    required this.dH,
    this.child,
    required this.onPressed,
    required this.buttonText,
    this.keyBoardHeight = 0,
    this.isLoading = false,
    this.bkgColor = Colors.white,
  });

  Map language = {};

  @override
  Widget build(BuildContext context) {
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Container(
      width: dW,
      decoration: BoxDecoration(color: bkgColor, boxShadow: [
        if (bkgColor == Colors.white)
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            offset: const Offset(0, -1),
            spreadRadius: 0,
            blurRadius: 5,
          )
      ]),
      padding: EdgeInsets.only(
        top: dW * 0.02,
        bottom: dW *
            (keyBoardHeight > 0
                ? 0.025
                : Platform.isIOS && dH > 850
                    ? 0.06
                    : 0.03),
        left: dW * 0.04,
        right: dW * 0.04,
      ),
      child: child ??
          CustomButton(
            width: dW * 0.9,
            height: dW * 0.13,
            onPressed: onPressed,
            isLoading: isLoading,
            buttonText: buttonText,
          ),
    );
  }
}
