import 'dart:async';
import 'dart:io';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import '../../fontSizes.dart';
import '../../homeModule/screens/homeScreen.dart';

import '../../commonWidgets/circular_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonWidgets/dialog_box.dart';
import '../../commonWidgets/raised_button.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import '../../commonWidgets/policy_text.dart';
import '../../authModule/screens/personal_info_screen.dart';
import '../../commonWidgets/btm_nav_bar.dart';

class VerifyOtpScreen extends StatefulWidget {
  final VerifyOtpScreenArguments args;
  const VerifyOtpScreen({required this.args});
  @override
  _VerifyOtpScreenState createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final TextEditingController _otpController = TextEditingController();
  var userDetails;
  bool isMobileNoVerified = true;
  bool _isLoading = false;
  FocusNode otpFocusNode = FocusNode();
  bool isReadyToResend = false;
  bool inCorrect = false;
  var userExistance;
  bool isUsernameAlreadyExist = false;
  int endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 30;
  Map language = {};
  // int endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 5;

  late Timer _timer;
  int _start = 30;
  int otpSentCount = 1;

  void startTimer() {
    _start = 30;
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(
      oneSec,
      (Timer timer) {
        if (_start == 0) {
          setState(() {
            timer.cancel();
            isReadyToResend = true;
          });
        } else {
          setState(() {
            _start--;
          });
        }
      },
    );
  }

  _checkForUserName(String mobileNo) async {
    userExistance =
        await Provider.of<AuthProvider>(context, listen: false).isUserExists(
      phone: mobileNo,
    );
    if (userExistance['message'] == "User Already exists") {
      isUsernameAlreadyExist = true;
    } else {
      isUsernameAlreadyExist = false;
    }
    return isUsernameAlreadyExist;
  }

  checkUserAndLogin() async {
    try {
      await _checkForUserName(widget.args.mobileNo!);
      if (isUsernameAlreadyExist) {
        goToBottomNav();
      } else {
        pushAndRemoveUntil(context, NamedRoute.personalInfoScreen,
            arguments: widget.args.mobileNo.toString());

        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      print(e);
      setState(() {
        _isLoading = false;
      });
    }
  }

  showDialogBox(String error) {
    return customDialogBox(
      title: 'Alert',
      titleStyle: const TextStyle(
          fontSize: 22, fontWeight: FontWeight.w500, color: Colors.black),
      content: error,
      contentStyle: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.w400, color: Colors.black),
      okBtnText: 'Okay',
      okBtnStyle: const TextStyle(
          fontSize: 15, fontWeight: FontWeight.w400, color: Colors.lightBlue),
      okBtnPress: () => {Navigator.of(context).pop()},
      context: context,
    );
  }

  changeNumberAndSave() async {
    final response = await Provider.of<AuthProvider>(context, listen: false)
        .changeNumberAndSave(body: {'phone': widget.args.mobileNo!});

    setState(() {
      _isLoading = false;
    });

    if (response['success']) {
      showSnackbar(
          response['message'] ?? 'Number updated successfully', Colors.green);
      pop(context);
      dataPop(context, widget.args.mobileNo);
    } else {
      showSnackbar(
          response['message'] ?? 'Failed to update number', Colors.red);
    }
  }

  Future<void> save() async {
    if (_otpController.text.isEmpty) {
      setState(() {
        inCorrect = true;
      });
      showSnackbar(language['emptyOtp'], Colors.red);
      return;
    } else if (_otpController.text.length < 6) {
      setState(() {
        inCorrect = true;
      });
      showSnackbar(language['invalidOtp'], Colors.red);

      return;
    }
    final otp = _otpController.text;
    try {
      setState(() {
        inCorrect = false;
        _isLoading = true;
      });

      final data = await Provider.of<AuthProvider>(context, listen: false)
          .verifyOTPofUser(widget.args.mobileNo.toString(), otp);
      if (data == 'success') {
        if (widget.args.changeNumber) {
          await changeNumberAndSave();
        } else {
          await checkUserAndLogin();
        }
      } else {
        showSnackbar('Incorrect OTP', Colors.red);

        setState(() {
          _isLoading = false;
          inCorrect = true;
        });
      }
    } catch (e) {
      showSnackbar('Incorrect OTP', Colors.red);
      setState(() {
        _isLoading = false;
        inCorrect = true;
      });
    }
  }

  resendOTPToUser() async {
    try {
      setState(() {
        otpSentCount += 1;
        if (otpSentCount > 3) {
          isReadyToResend = false;
        }
      });
      if (isReadyToResend) {
        setState(() {
          _timer.cancel();
          isReadyToResend = false;
          startTimer();
        });
        final data = await Provider.of<AuthProvider>(context, listen: false)
            .resendOTPtoUser(widget.args.mobileNo.toString(), 'text');
        if (data != "success") {
          showSnackbar('Something went wrong', Colors.red);
        }
      }
    } catch (e) {
      print(e);
    }
  }

  Future<bool> _willPopCallback() async {
    // SystemChannels.platform.invokeMethod('SystemNavigator.pop');
    Navigator.of(context).pop();
    return true;
  }

  goToBottomNav() {
    final userRole =
        Provider.of<AuthProvider>(context, listen: false).user.userRole;

    pushAndRemoveUntil(context, NamedRoute.bottomNavBarScreen);

    // Navigator.of(context).pushAndRemoveUntil(
    //   MaterialPageRoute(
    //     builder: (context) => HomeScreen(),
    //   ),
    //   (Route<dynamic> route) => false,
    // );
  }

  @override
  void dispose() {
    super.dispose();
    _timer.cancel();
  }

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  void onEnd() {
    setState(() {
      isReadyToResend = true;
    });
    print('onEnd');
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(horizontal: width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: width * 0.05),
              Row(
                children: [
                  InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Icon(Icons.arrow_back),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: height * 0.1,
                  bottom: height * 0.06,
                ),
                child: SvgPicture.asset(
                  'assets/images/verify_otp_screen_image.svg',
                  height: width * 0.25,
                ),
              ),
              Container(
                margin: const EdgeInsets.only(left: 3),
                child: Text(
                  language["verification"],
                  style: Theme.of(context).textTheme.headline2?.copyWith(
                        fontSize: textScaleFactor * headline22,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                ),
              ),
              SizedBox(height: width * 0.015),
              Container(
                alignment: Alignment.topLeft,
                child: Text(
                  language['enterCode'],
                  style: Theme.of(context).textTheme.headline2?.copyWith(
                        fontSize: textScaleFactor * headline12,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey,
                      ),
                  textAlign: TextAlign.left,
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: width * 0.015),
                alignment: Alignment.topLeft,
                child: Text(
                  "+91 ${widget.args.mobileNo}",
                  style: Theme.of(context).textTheme.headline2?.copyWith(
                        fontSize: textScaleFactor * headline12,
                        fontWeight: FontWeight.w400,
                        color: Colors.black,
                      ),
                  textAlign: TextAlign.left,
                ),
              ),
              SizedBox(height: width * 0.07),
              Container(
                // height: width * 0.12,
                width: width * 0.87,
                margin: EdgeInsets.only(left: 5),
                child: PinCodeTextField(
                  appContext: context,
                  backgroundColor: Colors.transparent,
                  enablePinAutofill: true,
                  pastedTextStyle: TextStyle(
                    color: Colors.black,
                    fontSize: textScaleFactor * 22,
                    fontWeight: FontWeight.w600,
                  ),
                  length: 6,
                  controller: _otpController,
                  autoDismissKeyboard: true,
                  cursorWidth: 1.5,
                  cursorHeight: width * 0.05,
                  cursorColor: Colors.black,
                  focusNode: otpFocusNode,
                  enableActiveFill: true,
                  animationType: AnimationType.fade,
                  keyboardType: TextInputType.number,
                  textStyle: TextStyle(
                    color: Colors.black,
                    fontSize: textScaleFactor * 22,
                    letterSpacing: 0,
                    fontWeight: FontWeight.w600,
                  ),
                  pinTheme: PinTheme(
                    fieldHeight: width * 0.12,
                    fieldWidth: width * 0.12,
                    shape: PinCodeFieldShape.underline,
                    // borderRadius: BorderRadius.circular(30),
                    borderWidth: 0.8,
                    activeColor: Colors.black,
                    activeFillColor: Colors.transparent,
                    selectedColor: Colors.black,
                    selectedFillColor: Colors.transparent,
                    disabledColor: Colors.black,
                    inactiveColor: Colors.black,
                    inactiveFillColor: Colors.transparent,
                  ),
                  onChanged: (val) {
                    if (val.length > 0) {
                      setState(() {
                        inCorrect = false;
                      });
                    }
                  },
                  validator: (value) {
                    if (value!.length == 0) {
                      return language['emptyOtp'];
                    }
                  },
                ),
              ),
              SizedBox(height: width * 0.06),
              buildRaisedButton(
                width,
                width * 0.12,
                _isLoading
                    ? () {}
                    : () {
                        save();
                      },
                _isLoading
                    ? circularForButton(width * 0.05)
                    : Text(
                        language['verifyOtp'],
                        style: Theme.of(context).textTheme.headline2?.copyWith(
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
              SizedBox(height: width * 0.03),
              Row(
                children: [
                  Container(
                      margin: EdgeInsets.only(bottom: width * 0.09),
                      alignment: Alignment.bottomCenter,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // if (_start != 0)
                          //   Container(
                          //     margin: EdgeInsets.only(
                          //         top: width * 0.02, right: width * 0.02),
                          //     child: Text(
                          //       _start == 0
                          //           ? '0:00'
                          //           : _start > 9
                          //               ? "Didn\'t get it? Resend code in: 0:"
                          //               : "Didn\'t get it? Resend code in: 0:0",
                          //       style: TextStyle(
                          //         fontSize: textScaleFactor * 13.5,
                          //         color: otpSentCount > 3
                          //             ? Colors.grey
                          //             : Colors.black,
                          //       ),
                          //     ),
                          //   ),
                          // if (_start == 0)
                          Container(
                            padding:
                                EdgeInsets.symmetric(vertical: width * 0.024),
                            child: InkWell(
                              onTap: !isReadyToResend
                                  ? null
                                  : otpSentCount > 3
                                      ? () {
                                          showSnackbar(
                                              language['outOfAttempts'],
                                              Colors.red);
                                          return;
                                        }
                                      : () {
                                          resendOTPToUser();
                                        },
                              child: RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: language['didntGetOtp'],
                                      style: TextStyle(
                                        fontSize: textScaleFactor * 15,
                                        color: otpSentCount >= 3
                                            ? Colors.grey
                                            : Colors.black87,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    TextSpan(
                                      text: language['resend'],
                                      style: TextStyle(
                                        fontSize: textScaleFactor * 15,
                                        color: !isReadyToResend
                                            ? Colors.grey
                                            : otpSentCount >= 3
                                                ? Colors.grey
                                                : Theme.of(context)
                                                    .primaryColor,
                                        fontFamily: 'Poppins',
                                      ),
                                    ),
                                    if (_start != 0)
                                      TextSpan(
                                        text: _start == 0
                                            ? '0:00'
                                            : _start > 9
                                                ? " ${language['in']} : 0:${_start}"
                                                : " ${language['in']} : 0:0${_start}",
                                        style: TextStyle(
                                          fontSize: textScaleFactor * 15,
                                          color: otpSentCount >= 3
                                              ? Colors.grey
                                              : Colors.black87,
                                          fontFamily: 'Poppins',
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )),
                ],
              ),
              if (otpSentCount > 1)
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    margin: EdgeInsets.only(top: width * 0.04),
                    child: Text(
                      'A new OTP has been sent\n( out of 3 attempts)',
                      style: TextStyle(
                        fontSize: textScaleFactor * 13,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).primaryColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              // Expanded(
              //   child: Align(
              //     alignment: Alignment.bottomCenter,
              //     child: Container(
              //       margin: EdgeInsets.only(
              //           bottom: Platform.isIOS && width > 890
              //               ? width * 0.05
              //               : width * 0.03),
              //       child: buildPolicyText(
              //         width,
              //         context,
              //         textScaleFactor,
              //       ),
              //     ),
              //   ),
              // )
            ],
          ),
        ),
      ),
    );
  }
}
