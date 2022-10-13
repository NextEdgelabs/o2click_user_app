import 'package:o2click/navigation/navigators.dart';

import '../navigation/routes.dart';
import 'policy_widget.dart';
import 'package:flutter/material.dart';

Widget buildPolicyText(
  double width,
  BuildContext context,
  double textScaleFactor,
) {
  return SingleChildScrollView(
    child: Container(
      constraints: BoxConstraints(maxWidth: width * 0.8),
      width: width,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).size.width * 0.05,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FittedBox(
                child: Text(
                  'By continuing you agree to the',
                  style: TextStyle(
                    fontSize: textScaleFactor * 9,
                    color: Colors.black,
                    letterSpacing: .48,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  push(context, NamedRoute.legalTermsScreen);
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => PolicyWidget(
                  //       state: 'TERMSANDCONDITION',
                  //     ),
                  //   ),
                  // );
                },
                child: FittedBox(
                  child: Text(
                    ' Terms of services ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                      // color: Color.fromRGBO(55, 95, 190, 1),
                      fontSize: textScaleFactor * 9.5,
                      letterSpacing: .48,
                    ),
                  ),
                ),
              ),
              FittedBox(
                child: Text(
                  'and ',
                  style: TextStyle(
                    fontSize: textScaleFactor * 9,
                    letterSpacing: .48,
                  ),
                  softWrap: true,
                ),
              ),
            ],
          ),
          SizedBox(height: width * 0.005),
          GestureDetector(
            onTap: () {
              push(context, NamedRoute.legalTermsScreen);
              // Navigator.push(
              //   context,
              //   MaterialPageRoute(
              //     builder: (context) => PolicyWidget(
              //       state: 'PRIVACYPOLICY',
              //     ),
              //   ),
              // );
            },
            child: FittedBox(
              child: Text(
                'Privacy policy',
                softWrap: true,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                  // color: Color.fromRGBO(55, 95, 190, 1),
                  fontSize: textScaleFactor * 9.5,
                  letterSpacing: .48,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
