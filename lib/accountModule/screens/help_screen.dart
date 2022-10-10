import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';

class HelpScreen extends StatefulWidget {
  const HelpScreen({Key? key}) : super(key: key);

  @override
  State<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends State<HelpScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  Map language = {};

  customOptionTile(
      {required String text,
      required Function onTap,
      bool borderRequired = true}) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => onTap(),
          child: Container(
            decoration: BoxDecoration(
                color: Colors.transparent,
                border: Border(
                    bottom: BorderSide(
                        color: borderRequired
                            ? Color(0xffD9D9D9)
                            : Colors.transparent,
                        width: 1))),
            padding: EdgeInsets.symmetric(
              vertical: dW * 0.04,
            ),
            // margin: EdgeInsets.only(top: dW * 0.02, bottom: dW * 0.02),
            // height: dW * 0.13,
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
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(context: context, text: 'Help'),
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
                      offset: Offset(0, 2),
                      spreadRadius: 0,
                      blurRadius: 2,
                      color: Colors.black12)
                ]),
            child: Column(children: [
              customOptionTile(
                  text: language['faqs'],
                  onTap: () => push(context, NamedRoute.faqScreen)),
              customOptionTile(
                  text: language['legalTerms'],
                  onTap: () {
                    push(context, NamedRoute.legalTermsScreen);
                  },
                  borderRequired: false),
            ]))
      ]),
    );
  }
}
