import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/common_widgets.dart';

import '../../commonWidgets/raised_button.dart';

class SelectLanguageScreen extends StatefulWidget {
  const SelectLanguageScreen({Key? key}) : super(key: key);

  @override
  State<SelectLanguageScreen> createState() => _SelectLanguageScreenState();
}

class _SelectLanguageScreenState extends State<SelectLanguageScreen> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;
  String selectedLanguage = '';

  customLanguageTile({required String language}) {
    return Padding(
      padding: EdgeInsets.only(bottom: dW * 0.04),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedLanguage = language;
          });
        },
        child: Container(
          width: dW,
          padding:
              EdgeInsets.symmetric(horizontal: dW * 0.04, vertical: dW * 0.03),
          constraints: BoxConstraints(minHeight: dW * 0.12),
          decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(width: 1, color: Colors.grey.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                    offset: Offset(0, 3),
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 3)
              ]),
          child: Row(
            children: [
              Text(language,
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: tS * 18,
                      )),
              Spacer(),
              SvgPicture.asset(
                  selectedLanguage == language
                      ? 'assets/svgIcons/selected_bullet_icon.svg'
                      : 'assets/svgIcons/unselected_bullet_icon.svg',
                  height: dW * 0.06)
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(context: context, text: 'Language'),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
        child: Column(
          children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding:
                          EdgeInsets.only(top: dW * 0.05, bottom: dW * 0.06),
                      child: Text('Choose your preffered language',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black.withOpacity(0.6),
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * 14,
                                  )),
                    ),
                    customLanguageTile(language: 'English'),
                    customLanguageTile(language: 'Hindi'),
                    customLanguageTile(language: 'Marathi'),
                  ]),
            ),
            Padding(
              padding: EdgeInsets.symmetric(vertical: dW * 0.03),
              child: buildRaisedButton(
                dW,
                dW * 0.12,
                () {},
                Text(
                  'Continue',
                  style: Theme.of(context).textTheme.headline2?.copyWith(
                        fontSize: tS * 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: .50,
                        color: Colors.white,
                      ),
                ),
                TargetPlatform.android,
                Theme.of(context).primaryColor,
                10,
              ),
            )
          ],
        ),
      ),
    );
  }
}
