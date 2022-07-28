import 'package:flutter/material.dart';
import 'package:o2click/accountModule/screens/faq_screen.dart';
import 'package:o2click/common_widgets.dart';

import '../../fontSizes.dart';

class FAQAnserScreen extends StatelessWidget {
  FAQAnserScreen({required this.faq});
  final FAQQuestion faq;

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(context: context, text: ''),
      body: SingleChildScrollView(
        padding:
            EdgeInsets.symmetric(horizontal: dW * 0.04, vertical: dW * 0.06),
        physics: BouncingScrollPhysics(),
        child: Container(
          padding:
              EdgeInsets.symmetric(horizontal: dW * 0.04, vertical: dW * 0.03),
          width: dW,
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  offset: Offset(0, 2),
                  spreadRadius: 0,
                  blurRadius: 2,
                  color: Colors.black12,
                )
              ]),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(faq.question,
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      height: 2,
                      fontSize: tS * headline14,
                    )),
            SizedBox(height: dW * 0.03),
            Text(faq.answer,
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                      height: 2,
                      fontSize: tS * headline14,
                    ))
          ]),
        ),
      ),
    );
  }
}
