import 'package:flutter/material.dart';

import '../colors.dart';
import 'circular_loader.dart';

class CustomButton extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final Function? onPressed;
  final String buttonText;
  final Color? buttonColor;
  final Color? diabledButtonColor;
  final TextStyle? buttonTextSyle;
  final bool isLoading;
  final double bottomMargin;
  final Widget? customerLoader;
  final Widget? child;

  const CustomButton({
    required this.width,
    required this.height,
    this.radius = 10,
    this.onPressed,
    this.buttonText = '',
    this.buttonColor,
    this.diabledButtonColor,
    this.buttonTextSyle,
    this.isLoading = false,
    this.bottomMargin = 0,
    this.customerLoader,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final double tS = MediaQuery.of(context).textScaleFactor;
    return Container(
      width: width,
      height: height,
      margin: EdgeInsets.only(bottom: bottomMargin),
      child: ElevatedButton(
        onPressed:
            onPressed == null ? null : () => isLoading ? () {} : onPressed!(),
        style: ElevatedButton.styleFrom(
            backgroundColor: buttonColor ?? Theme.of(context).primaryColor,
            disabledBackgroundColor: diabledButtonColor ?? disabledColor,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(radius))),
        child: Center(
          child: isLoading
              ? customerLoader ?? circularForButton(width * 0.055)
              : child ??
                  Text(
                    buttonText,
                    style: buttonTextSyle ??
                        Theme.of(context).textTheme.headline1!.copyWith(
                              fontSize: tS * 18,
                              color: Colors.white,
                            ),
                  ),
        ),
      ),
    );
  }
}
