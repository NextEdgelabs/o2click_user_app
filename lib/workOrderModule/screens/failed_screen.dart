import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';

import '../../commonWidgets/raised_button.dart';

class FailedScreen extends StatelessWidget {
  const FailedScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
        body: Padding(
      padding:
          EdgeInsets.only(left: dW * 0.04, right: dW * 0.04, bottom: dW * 0.06),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Container(
                width: dW,
                alignment: Alignment.center,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SvgPicture.asset('assets/svgIcons/failed_icon.svg',
                        height: dW * 0.3),
                    SizedBox(height: dW * 0.12),
                    Text(
                        'Your Transaction Has Been Failed, Use Another Payment Method',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headline2?.copyWith(
                              fontSize: tS * 25,
                              fontWeight: FontWeight.w500,
                              letterSpacing: .50,
                              color: Colors.black,
                            )),
                  ],
                )),
          ),
          buildRaisedButton(
            dW,
            dW * 0.12,
            () {
              pop(context);
            },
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
          )
        ],
      ),
    ));
  }
}
