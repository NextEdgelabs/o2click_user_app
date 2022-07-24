import 'package:flutter/material.dart';
import 'package:o2click/commonFunctions.dart';

Widget getProfilePic(
    {required BuildContext context,
    required String name,
    required String? avatar,
    required double radius,
    Color? backgroundColor,
    double fontSize = 18,
    FontWeight? fontWeight,
    Color? fontColor,
    required double tS}) {
  return Container(
    width: radius,
    height: radius,
    alignment: Alignment.center,
    decoration: BoxDecoration(
        shape: BoxShape.circle,
        color:
            backgroundColor ?? Theme.of(context).primaryColor.withOpacity(0.2)),
    child: avatar == null || avatar == ''
        ? Text(getInitials(name),
            style: Theme.of(context).textTheme.headline5!.copyWith(
                fontSize: tS * fontSize,
                fontWeight: fontWeight != null ? fontWeight : FontWeight.w600,
                color: fontColor != null
                    ? fontColor
                    : Theme.of(context).primaryColor))
        : Container(
            width: radius,
            height: radius,
            decoration: BoxDecoration(shape: BoxShape.circle),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(500),
              child: Image.network(
                avatar,
                fit: BoxFit.cover,
              ),
            ),
          ),
  );
}

AppBar customAppBar(
        {required BuildContext context,
        required String text,
        bool darkTheme = false}) =>
    AppBar(
      elevation: 0.2,
      title: Text(text,
          style: Theme.of(context).textTheme.headline2!.copyWith(
                color: darkTheme ? Colors.white : Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: MediaQuery.of(context).textScaleFactor * 17,
              )),
      backgroundColor: darkTheme ? Colors.black : Colors.white,
      foregroundColor: darkTheme ? Colors.white : Colors.black,
    );
