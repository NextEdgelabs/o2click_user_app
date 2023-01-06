import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:localstorage/localstorage.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../commonWidgets/raised_button.dart';

class LoginScreen extends StatefulWidget {
  final LoginScreenArguments args;
  const LoginScreen({Key? key, required this.args}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LocalStorage storage = new LocalStorage('O2CLICK');

  bool isLoading = false;
  bool valid = true;

  TextEditingController mobileNo = new TextEditingController();
  FocusNode mobileFocus = FocusNode();
  Future<bool> _willPopCallback() async {
    return true;
    // SystemChannels.platform.invokeMethod('SystemNavigator.pop');
    // return true;
  }

  @override
  void initState() {
    super.initState();
  }

  getOTP() async {
    if (mobileNo.text.length == 0 ||
        (mobileNo.text.length > 10 || mobileNo.text.length < 10) ||
        (widget.args.changeNumber &&
            Provider.of<AuthProvider>(context, listen: false).user.phone ==
                mobileNo.text.trim())) {
      setState(() {
        valid = false;
      });
      return;
    }
    setState(() {
      valid = true;
    });

    try {
      setState(() {
        isLoading = true;
      });
      final data = await Provider.of<AuthProvider>(context, listen: false)
          .sendOTPtoUser(mobileNo.text.toString());
      if (!data["success"]) {
        showSnackbar(
            'Something went wrong, Check internet connection', Colors.red);
      } else {
        if (data['result']['type'] == 'success') {
          push(context, NamedRoute.verifyOtpScreen,
              arguments: VerifyOtpScreenArguments(
                mobileNo: mobileNo.text,
                changeNumber: widget.args.changeNumber,
                referralCode: widget.args.referralCode,
                referredByUserId: widget.args.referredByUserId,
              )).then((value) {});
        } else {
          showSnackbar(
              'Something went wrong, Check internet connection', Colors.red);
        }
      }
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    mobileNo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    final language = Provider.of<AuthProvider>(context).selectedLanguage;

    language["newNumberValidation"] = 'New number cannot be current number';
    language["enterNerNumber"] = 'Enter your new mobile number to proceed';

    return WillPopScope(
      onWillPop: _willPopCallback,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: width * 0.055),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: width * 0.05),
                if (widget.args.pop || widget.args.changeNumber)
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Row(
                      children: [
                        Icon(Icons.arrow_back),
                        SizedBox(width: width * 0.02),
                        Text(
                          'Back',
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xff363853),
                          ),
                        )
                      ],
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.only(
                    top: height * 0.12,
                    bottom: height * 0.08,
                  ),
                  child: SvgPicture.asset(
                    'assets/images/phone_number_screen_image.svg',
                    height: width * 0.2,
                  ),
                ),
                Text(
                  language['mobileNumber'],
                  style: TextStyle(
                    fontSize: textScaleFactor * 20,
                    fontWeight: FontWeight.bold,
                    letterSpacing: .56,
                  ),
                ),
                SizedBox(height: width * 0.014),
                Text(
                  widget.args.changeNumber
                      ? language["enterNerNumber"]
                      : language['enterMobileNumberToProceed'],
                  style: TextStyle(
                    color: Color(0XFF77838F),
                    fontSize: textScaleFactor * 12.5,
                    fontWeight: FontWeight.w400,
                    letterSpacing: .48,
                  ),
                ),
                SizedBox(
                  height: width * 0.15,
                ),
                Column(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.01,
                        vertical: width * 0.005,
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(width * 0.02),
                            margin: EdgeInsets.only(left: width * 0.015),
                            child: SvgPicture.asset(
                                'assets/svgIcons/phone_icon.svg'),
                          ),
                          Container(
                            width: width * 0.7,
                            child: TextFormField(
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly
                              ],
                              style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                                // letterSpacing: .9,
                              ),
                              cursorColor: Theme.of(context).primaryColor,
                              decoration: InputDecoration(
                                  hintStyle: TextStyle(
                                      color: Colors.black.withOpacity(0.7),
                                      fontSize: textScaleFactor * 15,
                                      fontWeight: FontWeight.w400),
                                  hintText: language['enterMobileNumber'],
                                  counterStyle: TextStyle(
                                    height: double.minPositive,
                                  ),
                                  counterText: "",
                                  border: InputBorder.none),
                              controller: mobileNo,
                              focusNode: mobileFocus,
                              keyboardType: TextInputType.phone,
                              maxLength: 10,
                              onChanged: (value) {
                                if (value.length == 10) {
                                  mobileFocus.unfocus();
                                  setState(() {
                                    valid = true;
                                  });
                                }
                              },
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return 'Please enter a phone number';
                                } else if (value.length < 10) {
                                  return 'Please enter a valid phone number';
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    Divider(height: 1, thickness: 1.5, color: Colors.grey)
                  ],
                ),
                valid
                    ? SizedBox.shrink()
                    : Container(
                        alignment: Alignment.centerLeft,
                        padding: EdgeInsets.only(left: width * 0.12),
                        margin: EdgeInsets.symmetric(vertical: width * 0.015),
                        child: Text(
                          mobileNo.text.length == 0
                              ? language['emptyPhoneNumber']
                              : (mobileNo.text.length > 10 ||
                                      mobileNo.text.length < 10)
                                  ? language['invalidPhoneNumber']
                                  : language['newNumberValidation'],
                          maxLines: 2,
                          style: TextStyle(
                            color: Colors.red[700],
                            fontSize: textScaleFactor * 12.5,
                            letterSpacing: .3,
                          ),
                        ),
                      ),
                SizedBox(
                  height: valid ? width * 0.08 : width * 0.05,
                ),
                buildRaisedButton(
                  width,
                  width * 0.12,
                  isLoading ? () {} : () => getOTP(),
                  isLoading
                      ? circularForButton(width * 0.05)
                      : Text(
                          language['getOtp'],
                          style:
                              Theme.of(context).textTheme.headline2?.copyWith(
                                    fontSize: textScaleFactor * 16,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: .50,
                                    color: Colors.white,
                                  ),
                        ),
                  TargetPlatform.android,
                  Theme.of(context).primaryColor,
                  10,
                ),
                Spacer(),
                // Padding(
                //   padding: EdgeInsets.only(
                //       bottom: Platform.isIOS && width > 890
                //           ? width * 0.05
                //           : width * 0.03),
                //   child: Align(
                //     alignment: Alignment.bottomCenter,
                //     child: Container(
                //       margin: EdgeInsets.only(bottom: height * 0.004),
                //       child: buildPolicyText(
                //         width,
                //         context,
                //         textScaleFactor,
                //       ),
                //     ),
                //   ),
                // ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
