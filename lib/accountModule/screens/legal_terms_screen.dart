import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/common_widgets.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

class LegalTermsScreen extends StatefulWidget {
  const LegalTermsScreen({Key? key}) : super(key: key);

  @override
  State<LegalTermsScreen> createState() => _LegalTermsScreenState();
}

class _LegalTermsScreenState extends State<LegalTermsScreen> {
  bool isLoading = false;
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  String policyText = '';

  myInit() async {
    var responseData;
    setState(() {
      isLoading = true;
    });
    responseData = await Provider.of<AuthProvider>(context, listen: false)
        .getAppConfig('PrivacyPolicy');

    policyText = responseData['result']['value'];
    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    myInit();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(
          context: context,
          text: Provider.of<AuthProvider>(context, listen: false)
              .selectedLanguage['termsOfServices']),
      body: screenBody(),
    );
  }

  screenBody() {
    return SingleChildScrollView(
      physics: BouncingScrollPhysics(),
      child: Padding(
        padding: EdgeInsets.symmetric(
            vertical: Platform.isIOS ? dW * 0.06 : dW * 0.03,
            horizontal: dW * 0.03),
        child: SafeArea(
          child: isLoading
              ? Container(
                  alignment: Alignment.center,
                  height: dH * 0.8,
                  child: CircularLoader(android: 12, iOS: 12),
                )
              : Container(
                  // margin: EdgeInsets.only(top: dW * 0.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: dW * 0.04,
                      ),
                      Html(
                        data: policyText,
                        // softWrap: true,
                        // style: TextStyle(
                        //     fontSize: textScale * 14,
                        //     fontWeight: FontWeight.w400,
                        //     color: Color(0XFF707070)),
                      ),
                      SizedBox(
                        height: dW * 0.04,
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
