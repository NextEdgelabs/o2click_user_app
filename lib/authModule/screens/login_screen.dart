import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:localstorage/localstorage.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../authModule/screens/verify_otp_screen.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../commonWidgets/policy_text.dart';
import '../../commonWidgets/raised_button.dart';

class LoginScreen extends StatefulWidget {
  final String? referralCode;
  final bool pop;
  final String? referredByUserId;
  const LoginScreen({
    Key? key,
    this.referralCode,
    this.referredByUserId,
    this.pop = false,
  }) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LocalStorage storage = new LocalStorage('O2CLICK');

  bool isLoading = false;
  bool valid = true;

  TextEditingController mobileNo = new TextEditingController();
  FocusNode mobileFocus = FocusNode();
  GlobalKey<FormState> _formKey = GlobalKey<FormState>();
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
    // await Provider.of<AuthProvider>(context,listen: false).isUserExists("7021197820");

    //  return;

    if (mobileNo.text.length == 0 ||
        (mobileNo.text.length > 10 || mobileNo.text.length < 10)) {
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
        // callToastMessage('Something went wrong');
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => VerifyOtpScreen(
              mobileNo: mobileNo.text,
              referralCode: widget.referralCode,
              referredByUserId: widget.referredByUserId,
            ),
          ),
        ).then((value) {});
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
                if (widget.pop)
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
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
                    bottom: height * 0.03,
                  ),
                  child: SvgPicture.asset(
                    'assets/svgIcons/Phone.svg',
                    // height: width * 0.1,
                  ),
                ),
                Text(
                  "Phone Number",
                  style: TextStyle(
                    fontSize: textScaleFactor * 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: .56,
                  ),
                ),
                SizedBox(height: width * 0.014),
                Text(
                  "Please enter your phone number to proceed",
                  style: TextStyle(
                    color: Color(0XFF77838F),
                    fontSize: textScaleFactor * 12,
                    fontWeight: FontWeight.w400,
                    letterSpacing: .48,
                  ),
                ),
                SizedBox(
                  height: width * 0.15,
                ),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: width * 0.01,
                    vertical: width * 0.005,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0XFFEAEAEA),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(width * 0.02),
                        margin: EdgeInsets.only(left: width * 0.015),
                        child: Text(
                          "+91",
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                            fontSize: textScaleFactor * 16,
                          ),
                        ),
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
                          decoration: InputDecoration(
                              hintStyle: TextStyle(
                                color: Color(0xff77838F),
                                fontSize: textScaleFactor * 13,
                              ),
                              hintText: "Enter your phone number",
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
                valid
                    ? SizedBox.shrink()
                    : Container(
                        alignment: Alignment.center,
                        margin: EdgeInsets.symmetric(vertical: width * 0.015),
                        child: Text(
                          mobileNo.text.length == 0
                              ? 'Please enter your phone number'
                              : 'Please enter valid phone number',
                          style: TextStyle(
                            color: Colors.red[700],
                            fontSize: textScaleFactor * 11.5,
                          ),
                        ),
                      ),
                SizedBox(
                  height: valid ? width * 0.08 : width * 0.05,
                ),
                buildRaisedButton(
                  width,
                  width * 0.12,
                  isLoading
                      ? () {}
                      : () {
                          getOTP();
                        },
                  isLoading
                      ? circularForButton(width)
                      : Text(
                          'Get OTP',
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
                  30,
                ),
                Spacer(),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    margin: EdgeInsets.only(bottom: height * 0.004),
                    child: buildPolicyText(
                      width,
                      context,
                      textScaleFactor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
