import 'package:flutter/material.dart';

// ignore: must_be_immutable
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final title;
  final titleColor;
  final deviceWidth;
  final backgroundColor;
  final elevation;
  List<Widget>? action;
  final TabBar? bottom;
  final Function? actionMethod;
  CustomAppBar({
    required this.title,
    required this.deviceWidth,
    this.action,
    this.bottom,
    this.backgroundColor = Colors.white,
    this.titleColor = Colors.black,
    this.elevation = 0.0,
    this.actionMethod,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: deviceWidth * 0.15,
      backgroundColor: backgroundColor,
      elevation: elevation,
      actions: action,
      leading: IconButton(
        onPressed: () =>
            actionMethod != null ? actionMethod!() : Navigator.pop(context),
        icon: Icon(
          Icons.arrow_back_outlined,
          color: titleColor,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: .38,
        ),
      ),
      bottom: bottom,
      titleSpacing: 0,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(deviceWidth * 0.145);
}
