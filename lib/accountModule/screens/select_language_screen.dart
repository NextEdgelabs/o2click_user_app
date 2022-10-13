import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:localstorage/localstorage.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/common_widgets.dart';
import 'package:provider/provider.dart';

import '../../colors.dart';
import '../../commonWidgets/raised_button.dart';
import '../../navigation/arguments.dart';
import '../../navigation/navigators.dart';
import '../../navigation/routes.dart';

class SelectLanguageScreen extends StatefulWidget {
  final SelectLanguageScreenArguments args;
  const SelectLanguageScreen({Key? key, required this.args}) : super(key: key);

  @override
  State<SelectLanguageScreen> createState() => _SelectLanguageScreenState();
}

class _SelectLanguageScreenState extends State<SelectLanguageScreen> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;
  String selectedLanguageString = '';
  String currentLanguageString = '';
  bool isLoading = false;
  bool isSetting = false;
  final LocalStorage storage = LocalStorage('O2CLICK');

  Map language = {};
  List availableLanguages = [];

  fetchAndSetSelectedLanguageData() async {
    try {
      setState(() {
        isSetting = true;
      });

      final response = await Provider.of<AuthProvider>(context, listen: false)
          .getAppConfig('Customer-$selectedLanguageString');

      if (response['success']) {
        Provider.of<AuthProvider>(context, listen: false)
            .setLanguageInStorage(selectedLanguageString);

        currentLanguageString = selectedLanguageString;
        if (widget.args.fromOnboarding) {
          pushAndRemoveUntil(context, NamedRoute.onBoardingScreen,
              arguments: OnBoardingScreenArguments(
                  referralCode: widget.args.referralCode,
                  referredByUserId: widget.args.referredByUserId));
        } else {
          showSnackbar('Language set to $selectedLanguageString', greenPrimary);
        }
      }
      //
    } finally {
      setState(() {
        isSetting = false;
      });
    }
  }

  // confirmDialogBox(String sL) {
  //   customDialogBox(
  //     okBtnPress: () async {
  //       fetchAndSetSelectedLanguageData(sL);
  //       Navigator.pop(context);
  //       return false;
  //     },
  //     cancelBtnPress: () {
  //       Navigator.pop(context);
  //       return false;
  //     },
  //     context: context,
  //     contentStyle: TextStyle(fontSize: tS * 15),
  //     title: 'Confirm',
  //     titleStyle: TextStyle(fontSize: tS * 20, fontWeight: FontWeight.w500),
  //     content: 'Are you sure you want to change to $sL language?',
  //     okBtnText: 'YES',
  //     cancelBtnText: 'NO',
  //     okBtnStyle: TextStyle(color: Theme.of(context).primaryColor),
  //     cancelBtnStyle: TextStyle(color: Colors.grey),
  //   );
  // }

  customLanguageTile({required String languageString, required String svg}) {
    bool isSelected = languageString == selectedLanguageString;
    return Padding(
      padding: EdgeInsets.only(bottom: dW * 0.04),
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedLanguageString = languageString;
          });
        },
        child: Container(
          width: dW,
          padding: isSelected
              ? EdgeInsets.symmetric(
                  horizontal: dW * (0.06 - 0.007),
                  vertical: dW * (0.07 - 0.007))
              : EdgeInsets.symmetric(
                  horizontal: dW * 0.06, vertical: dW * 0.07),
          // constraints: BoxConstraints(minHeight: dW * 0.12),
          decoration: BoxDecoration(
              color: Colors.white,
              border: isSelected
                  ? Border.all(
                      width: dW * 0.008, color: Theme.of(context).primaryColor)
                  : Border.all(
                      width: dW * 0.001, color: Colors.grey.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                    offset: Offset(0, 3),
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 1,
                    blurRadius: 3)
              ]),
          child: Row(
            children: [
              Text(language['${languageString}ToDisplay'],
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : greyTextColor,
                        fontWeight: FontWeight.w500,
                        fontSize: tS * 22,
                      )),
              Spacer(),
              SvgPicture.asset(
                svg,
                width: dW * 0.32,
              )
            ],
          ),
        ),
      ),
    );
  }

  fetchAvailableLanguages() async {
    try {
      setState(() {
        isLoading = true;
      });

      final response = await Provider.of<AuthProvider>(context, listen: false)
          .getAppConfig('AvailableLanguages');
      if (response['result'] != null && response['result']['value'] != null) {
        availableLanguages = response['result']['value'];
      }
//
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  getCurrentLanguage() async {
    await storage.ready;
    var languageMap = storage.getItem('language');

    // if (!widget.args.fromOnboarding) {
    if (languageMap != null) {
      languageMap = json.decode(languageMap);
      selectedLanguageString = currentLanguageString = languageMap['language'];
    } else {
      selectedLanguageString = currentLanguageString = 'English';
    }
    // }
  }

  @override
  void initState() {
    super.initState();
    fetchAvailableLanguages();
    getCurrentLanguage();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;

    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: widget.args.fromOnboarding
          ? null
          : customAppBar(context: context, text: language['language']),
      body: Stack(
        children: [
          Container(
            height: dH,
            width: dW,
            padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
            child: isLoading
                ? Center(child: CircularLoader(android: dW * 0.07, iOS: 11.0))
                : Column(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.args.fromOnboarding)
                                  Padding(
                                    padding: EdgeInsets.only(
                                        top: dW * 0.15, bottom: dW * 0.0),
                                    child: Text(language['selectYourLanguage'],
                                        style: Theme.of(context)
                                            .textTheme
                                            .headline2!
                                            .copyWith(
                                              color: greyTextColor,
                                              fontWeight: FontWeight.w500,
                                              fontSize: tS * 26,
                                            )),
                                  ),
                                Padding(
                                  padding: EdgeInsets.only(
                                      top: dW * 0.05, bottom: dW * 0.06),
                                  child: Text(language['choosePreferredLang'],
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline2!
                                          .copyWith(
                                            color: greyTextColor2,
                                            fontWeight: FontWeight.w500,
                                            fontSize: tS * 15,
                                          )),
                                ),
                                customLanguageTile(
                                    languageString: language['english'],
                                    svg: 'assets/svgIcons/english.svg'),
                                if (availableLanguages.contains('hindi'))
                                  customLanguageTile(
                                      languageString: language['hindi'],
                                      svg: 'assets/svgIcons/hindi.svg'),
                                if (availableLanguages.contains('marathi'))
                                  customLanguageTile(
                                      languageString: language['marathi'],
                                      svg: 'assets/svgIcons/marathi.svg'),
                              ]),
                        ),
                      ),
                      if (currentLanguageString != selectedLanguageString ||
                          (widget.args.fromOnboarding &&
                              selectedLanguageString != ''))
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: dW * 0.035),
                          child: buildRaisedButton(
                            dW,
                            dW * 0.13,
                            fetchAndSetSelectedLanguageData,
                            Text(
                              widget.args.fromOnboarding
                                  ? language['continue']
                                  : language['setLanguage'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2
                                  ?.copyWith(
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
          if (isSetting && !widget.args.fromOnboarding)
            Container(
              height: dH,
              width: dW,
              color: Colors.black26,
              child: CircularLoader(android: dW * 0.07, iOS: 11.0),
            ),
        ],
      ),
    );
  }
}
