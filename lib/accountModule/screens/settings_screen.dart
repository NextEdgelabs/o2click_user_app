import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:o2click/common_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  customOptionTile({required String text, required Function onTap}) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => onTap(),
          child: Container(
            color: Colors.transparent,
            // margin: EdgeInsets.only(top: dW * 0.02, bottom: dW * 0.02),
            height: dW * 0.13,
            child: Row(children: [
              SizedBox(width: dW * 0.03),
              Text(text,
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: tS * 17,
                      )),
              Spacer(),
              SvgPicture.asset('assets/svgIcons/arrow_right.svg'),
            ]),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(context: context, text: "Settings"),
      body: Column(children: [
        SizedBox(height: dW * 0.06),
        Container(
            margin: EdgeInsets.symmetric(horizontal: dW * 0.04),
            padding: EdgeInsets.symmetric(
                horizontal: dW * 0.03, vertical: dW * 0.03),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      offset: Offset(1, 2),
                      spreadRadius: 0.5,
                      blurRadius: 2,
                      color: Colors.grey.withOpacity(0.5))
                ]),
            child: Column(children: [
              customOptionTile(text: 'Change Password', onTap: () {}),
              customOptionTile(text: 'Notifications', onTap: () {}),
              customOptionTile(text: 'Permissions', onTap: () {}),
              customOptionTile(text: 'Review Services', onTap: () {})
            ]))
      ]),
    );
  }
}
