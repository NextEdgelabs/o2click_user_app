import 'dart:async';
import 'package:flutter_svg/flutter_svg.dart';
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
  final String? mobileNo;
  final String? referralCode;
  final String? referredByUserId;
  final Map<String, dynamic>? otherSignInData;
  final bool hideOptions;
  const VerifyOtpScreen({
    this.mobileNo,
    this.referralCode,
    this.referredByUserId,
    this.otherSignInData,
    this.hideOptions = false,
  });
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
  String errorText = 'Incorrect otp entered..';
  int endTime = DateTime.now().millisecondsSinceEpoch + 1000 * 30;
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

  _verifyOTP() async {
    try {
      await _checkForUserName(widget.mobileNo!);
      if (isUsernameAlreadyExist) {
        goToBottomNav();
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PersonalInfoScreen(
              mobileNumber: widget.mobileNo.toString(),
            ),
          ),
        );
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

  Future<void> save() async {
    if (_otpController.text.isEmpty) {
      setState(() {
        inCorrect = true;
        errorText = 'Please enter otp';
      });
      // callToastMessage('Please enter otp');
      return;
    } else if (_otpController.text.length < 6) {
      setState(() {
        inCorrect = true;
        errorText = 'Please enter valid otp';
      });
      // callToastMessage('Please enter valid otp');

      return;
    }
    final otp = _otpController.text;
    try {
      setState(() {
        inCorrect = false;
        _isLoading = true;
      });

      final data = await Provider.of<AuthProvider>(context, listen: false)
          .verifyOTPofUser(widget.mobileNo.toString(), otp);
      if (data == 'success') {
        await _verifyOTP();
      } else {
        // showDialogBox('Incorrect OTP entered..');
        // callToastMessage('Incorrect OTP entered');

        setState(() {
          _isLoading = false;
          inCorrect = true;
          errorText = 'Incorrect otp entered.';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        inCorrect = true;
        errorText = 'Incorrect otp entered.';
      });
      // callToastMessage('Incorrect OTP entered');

      // showDialogBox('Incorrect OTP entered.');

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
          isReadyToResend = false;
          startTimer();
        });
        // final data = await Provider.of<AuthProvider>(context, listen: false)
        //     .resendOTPtoUser(widget.mobileNo.toString(), 'text');
        // if (data != "success") {
        //   callToastMessage('Something went wrong');
        // }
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
    if (userRole == "Admin") {
      return;
    }

    if (userRole == "Driver")
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomeScreen()),
          (route) => false);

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
                  SizedBox(width: width * 0.02),
                  const Text(
                    'Back',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xff363853),
                    ),
                  )
                ],
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: height * 0.1,
                  bottom: height * 0.03,
                ),
                child: SvgPicture.asset(
                  'assets/svgIcons/Phone.svg',
                  // height: width * 0.2,
                ),
              ),
              Container(
                margin: const EdgeInsets.only(left: 3),
                child: const Text(
                  "Phone Verification",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(height: width * 0.03),
              Container(
                alignment: Alignment.topLeft,
                child: Text(
                  "Please enter the 6-digit code send you at",
                  style: TextStyle(
                    color: Color(0xff77838F),
                    fontSize: textScaleFactor * 12,
                    fontWeight: FontWeight.w400,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              Container(
                margin: EdgeInsets.only(top: width * 0.015),
                alignment: Alignment.topLeft,
                child: Text(
                  "+91 ${widget.mobileNo}",
                  style: TextStyle(
                    fontSize: textScaleFactor * 12,
                  ),
                  textAlign: TextAlign.left,
                ),
              ),
              SizedBox(
                height: width * 0.07,
              ),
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
                    shape: PinCodeFieldShape.circle,
                    // borderRadius: BorderRadius.circular(30),
                    borderWidth: 0.8,
                    activeColor: Colors.black,
                    activeFillColor: Colors.transparent,
                    selectedColor: Colors.black,
                    selectedFillColor: Colors.transparent,
                    disabledColor: Color(0xffEAEAEA),
                    inactiveColor: Color(0xffEAEAEA),
                    inactiveFillColor: Color(0xffEAEAEA),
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
                      return '';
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
                    ? circularForButton(width)
                    : Text(
                        'Verify OTP',
                        style: Theme.of(context).textTheme.headline2?.copyWith(
                              fontSize: textScaleFactor * 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: .50,
                              color: Colors.white,
                            ),
                      ),
                TargetPlatform.android,
                Theme.of(context).primaryColor,
                30,
              ),
              SizedBox(height: width * 0.03),
              Container(
                  margin: EdgeInsets.only(bottom: width * 0.09),
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (_start != 0)
                        Container(
                          margin: EdgeInsets.only(
                              top: width * 0.02, right: width * 0.02),
                          child: Text(
                            _start == 0
                                ? '0:00'
                                : _start > 9
                                    ? 'Resend code in: 0:'
                                    : 'Resend code in: 0:0',
                            style: TextStyle(
                              fontSize: textScaleFactor * 13.5,
                              color:
                                  otpSentCount > 3 ? Colors.grey : Colors.black,
                            ),
                          ),
                        ),
                      if (_start == 0)
                        Container(
                          padding:
                              EdgeInsets.symmetric(vertical: width * 0.024),
                          child: InkWell(
                            onTap: !isReadyToResend
                                ? null
                                : otpSentCount > 3
                                    ? () {}
                                    : () {
                                        resendOTPToUser();
                                      },
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: 'Didn\'t recieve the code? ',
                                    style: TextStyle(
                                      fontSize: textScaleFactor * 15,
                                      color: otpSentCount >= 3
                                          ? Colors.grey
                                          : Colors.black87,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Resend',
                                    style: TextStyle(
                                      fontSize: textScaleFactor * 15,
                                      color: !isReadyToResend
                                          ? Colors.grey
                                          : otpSentCount >= 3
                                              ? Colors.grey
                                              : Theme.of(context).primaryColor,
                                      fontFamily: 'Poppins',
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  )),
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
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    margin: EdgeInsets.only(bottom: width * 0.08),
                    child: buildPolicyText(
                      width,
                      context,
                      textScaleFactor,
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
