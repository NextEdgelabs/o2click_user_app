import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../../commonWidgets/raised_button.dart';

class DoneScreen extends StatefulWidget {
  final DoneScreenArguments? args;

  const DoneScreen({Key? key, this.args}) : super(key: key);

  @override
  State<DoneScreen> createState() => _DoneScreenState();
}

class _DoneScreenState extends State<DoneScreen> {
  refreshUser() async {
    final AuthProvider authProvider =
        Provider.of<AuthProvider>(context, listen: false);
    final UserModal user = authProvider.user;
    authProvider.isUserExists(phone: user.phone);
  }

  @override
  void initState() {
    super.initState();
    refreshUser();
  }

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    final language = Provider.of<AuthProvider>(context).selectedLanguage;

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
                    SvgPicture.asset('assets/svgIcons/done_icon.svg',
                        height: dW * 0.3),
                    SizedBox(height: dW * 0.12),
                    Text(
                        widget.args != null && widget.args!.message != ''
                            ? widget.args!.message
                            : language['requestSubmittedSuccessfully'],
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
              pushAndRemoveUntil(context, NamedRoute.bottomNavBarScreen);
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
