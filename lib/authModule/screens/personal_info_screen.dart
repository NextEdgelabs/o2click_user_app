import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';

import '../../commonWidgets/dialog_Box.dart';
import '../../homeModule/screens/homeScreen.dart';
import '../../authModule/providers/authProvider.dart';
import 'package:provider/provider.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../commonWidgets/circular_loader.dart';
import '../../commonWidgets/btm_nav_bar.dart';
import '../../commonWidgets/raised_button.dart';
import '../../fontSizes.dart';

class PersonalInfoScreen extends StatefulWidget {
  String mobileNumber;
  PersonalInfoScreen({Key? key, required this.mobileNumber}) : super(key: key);

  @override
  _PersonalInfoScreenState createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  //Controllers
  TextEditingController fullNameController = new TextEditingController();
  TextEditingController emailNameController = new TextEditingController();
  TextEditingController dobController = new TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  final gendersList = ["Male", 'Female', 'Other'];
  DateTime? selectedDate;
  String? gender;
  String? selectedGender;
  double textScaleFactor = 0.0;
  double deviceWidth = 0.0;
  bool agreed = false;

  showCupertinoTimePicker(double width, double height) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      elevation: 1.0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      builder: (builder) => Theme(
        data: Theme.of(context),
        child: Container(
          height: height * 0.3,
          child: Stack(
            children: [
              CupertinoDatePicker(
                initialDateTime: selectedDate,
                onDateTimeChanged: (DateTime date) {
                  selectedDate = date;
                  dobController.text =
                      DateFormat('dd-MMM-yyyy').format(selectedDate!);
                },
                minimumYear: 1950,
                maximumYear: 2250,
                mode: CupertinoDatePickerMode.date,
              ),
              Positioned(
                right: 0,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Icon(
                    Icons.clear,
                    color: Colors.black,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    ).then((value) {
      setState(() {});
    });
  }

  formSubmit() async {
    if (_formKey.currentState!.validate()) {
      if (!agreed) {
        showSnackbar('Please agree to the terms & conditions', Colors.red);
        return;
      }
      setState(() {
        isLoading = true;
      });
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      try {
        Map<String, String> userDetails = {
          "fullName": fullNameController.text,
          "fcmToken": fcmToken!,
          'signInWith': 'Phone',
          "phone": widget.mobileNumber,
          "role": "Customer",
          "email": emailNameController.text,
          "dob": dobController.text,
        };

        final response = await Provider.of<AuthProvider>(context, listen: false)
            .register(userDetails);
        if (response['success']) {
        } else {
          if (response['error']['keyPattern'].entries.first.key == 'phone') {
            // callToastMessage('This phone number is already registered.');
          } else if (response['error']['keyPattern'].entries.first.key ==
              'email') {
            // callToastMessage('This email is already registered.');
          }
        }
        setState(() {
          isLoading = false;
        });
      } catch (e) {
        // callToastMessage("Something went wrong ");
      }

      setState(() {
        isLoading = false;
      });

      pushAndRemoveUntil(context, NamedRoute.bottomNavBarScreen);
    }
  }

  customTextField(
      {required TextEditingController controller,
      required String hintText,
      TextInputType? textInputType,
      TextCapitalization? textCapitalization,
      required String? Function(String?)? validator}) {
    return TextFormField(
      // inputFormatters: [
      //   FilteringTextInputFormatter.digitsOnly
      // ],
      style: TextStyle(
          fontSize: textScaleFactor * 16,
          letterSpacing: .30,
          fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintStyle: Theme.of(context).textTheme.headline5!.copyWith(
            fontSize: textScaleFactor * headline16,
            color: Colors.black.withOpacity(0.4),
            fontWeight: FontWeight.w500),
        contentPadding: EdgeInsets.symmetric(
          horizontal: deviceWidth * 0.034,
          vertical: deviceWidth * 0.04,
        ),
        hintText: hintText,
        counterText: "",
        fillColor: Theme.of(context).primaryColor.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
          borderRadius: BorderRadius.circular(10),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      cursorColor: Colors.black,
      textCapitalization: textCapitalization != null
          ? textCapitalization
          : TextCapitalization.none,
      controller: controller,
      keyboardType: textInputType != null ? textInputType : TextInputType.text,
      maxLines: null,
      onChanged: (value) {},
      validator: validator,
    );
  }

  Future<bool> _willPopCallback() async {
    customDialogBox(
      okBtnPress: () {
        SystemChannels.platform.invokeMethod('SystemNavigator.pop');
        return true;
      },
      cancelBtnPress: () {
        Navigator.of(context).pop();
        return true;
      },
      context: context,
      title: 'Alert!',
      titleStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
      content: 'Do you wish to exit?',
      okBtnText: 'Yes',
      cancelBtnText: 'No',
      cancelBtnStyle: TextStyle(color: Colors.blue),
    );

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final deviceHeight = MediaQuery.of(context).size.height;
    deviceWidth = MediaQuery.of(context).size.width;
    textScaleFactor = MediaQuery.of(context).textScaleFactor;
    final language = Provider.of<AuthProvider>(context).selectedLanguage;

    return WillPopScope(
      onWillPop: _willPopCallback,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Container(
                  child: SingleChildScrollView(
                    padding:
                        EdgeInsets.symmetric(horizontal: deviceWidth * 0.05),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: deviceWidth * 0.2),
                          Container(
                            width: deviceWidth * 0.8,
                            child: Text(
                              language['createProfile'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: textScaleFactor * headline26,
                                  ),
                            ),
                          ),
                          SizedBox(height: deviceWidth * 0.12),
                          Container(
                            margin:
                                EdgeInsets.only(bottom: deviceWidth * 0.025),
                            constraints:
                                BoxConstraints(maxWidth: deviceWidth * 0.7),
                            child: Text(
                              language['fullName'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline5!
                                  .copyWith(
                                      fontSize: textScaleFactor * headline14,
                                      color: Colors.grey.withOpacity(0.9),
                                      fontWeight: FontWeight.w500),
                            ),
                          ),
                          Container(
                              child: customTextField(
                                  controller: fullNameController,
                                  textCapitalization: TextCapitalization.words,
                                  hintText: language['fullName'],
                                  validator: (value) {
                                    if (value!.isEmpty) {
                                      return language['nameValidation'];
                                    }
                                  })),
                          SizedBox(height: deviceWidth * 0.09),
                          Container(
                            margin:
                                EdgeInsets.only(bottom: deviceWidth * 0.025),
                            constraints:
                                BoxConstraints(maxWidth: deviceWidth * 0.7),
                            child: Text(
                              language['email'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline5!
                                  .copyWith(
                                      fontSize: textScaleFactor * headline14,
                                      color: Colors.grey.withOpacity(0.9),
                                      fontWeight: FontWeight.w500),
                            ),
                          ),
                          Container(
                              child: customTextField(
                                  controller: emailNameController,
                                  textInputType: TextInputType.emailAddress,
                                  hintText: 'E-mail',
                                  validator: (value) {
                                    if (value!.isEmpty) {
                                      return language['emailEmptyValidation'];
                                    } else if (!EmailValidator.validate(
                                        value)) {
                                      return language['emailInvalidValidation'];
                                    }
                                  })),
                          SizedBox(height: deviceWidth * 0.09),
                          Container(
                            margin:
                                EdgeInsets.only(bottom: deviceWidth * 0.025),
                            constraints:
                                BoxConstraints(maxWidth: deviceWidth * 0.7),
                            child: Text(
                              language['dob'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline5!
                                  .copyWith(
                                      fontSize: textScaleFactor * headline14,
                                      color: Colors.grey.withOpacity(0.9),
                                      fontWeight: FontWeight.w500),
                            ),
                          ),
                          Container(
                            child: InkWell(
                              splashColor: Colors.white,
                              onTap: () {
                                Platform.isIOS
                                    ? showCupertinoTimePicker(
                                        deviceWidth, deviceHeight)
                                    : showDatePicker(
                                        context: context,
                                        firstDate: DateTime(1900),
                                        initialDate: selectedDate != null
                                            ? selectedDate!
                                            : DateTime(
                                                DateTime.now().year - 18),
                                        lastDate:
                                            DateTime(DateTime.now().year - 18),
                                        initialEntryMode:
                                            DatePickerEntryMode.calendarOnly,
                                      ).then((date) {
                                        if (date != null) {
                                          setState(() {
                                            selectedDate = date;
                                            dobController.text =
                                                DateFormat('dd-MMM-yyyy')
                                                    .format(selectedDate!);
                                          });
                                        }
                                      });
                              },
                              child: IgnorePointer(
                                child: TextFormField(
                                    // inputFormatters: [
                                    //   FilteringTextInputFormatter.digitsOnly
                                    // ],

                                    style: TextStyle(
                                        fontSize: textScaleFactor * 16,
                                        letterSpacing: .30,
                                        fontWeight: FontWeight.w600),
                                    decoration: InputDecoration(
                                      hintStyle: Theme.of(context)
                                          .textTheme
                                          .headline5!
                                          .copyWith(
                                              fontSize:
                                                  textScaleFactor * headline16,
                                              color:
                                                  Colors.black.withOpacity(0.4),
                                              fontWeight: FontWeight.w500),
                                      contentPadding: EdgeInsets.symmetric(
                                          vertical: deviceWidth * 0.04,
                                          horizontal: deviceWidth * 0.034),
                                      hintText: language['dob'],
                                      fillColor: Theme.of(context)
                                          .primaryColor
                                          .withOpacity(0.1),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                            color:
                                                Theme.of(context).primaryColor),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                            color:
                                                Theme.of(context).primaryColor),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                            color:
                                                Theme.of(context).primaryColor),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                            color:
                                                Theme.of(context).primaryColor),
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      filled: true,
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(30),
                                        borderSide: BorderSide(
                                            color: Colors.grey.shade300),
                                      ),
                                      suffixIcon: Icon(
                                        Icons.calendar_today,
                                        size: 18,
                                        color: selectedDate != null
                                            ? Colors.black
                                            : Colors.black45,
                                      ),
                                    ),
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    cursorColor: Colors.black,
                                    textCapitalization:
                                        TextCapitalization.words,
                                    controller: dobController,
                                    keyboardType: TextInputType.text,
                                    onChanged: (value) {
                                      // widget.setExitValue();
                                    },
                                    validator: (value) {
                                      if (value!.isEmpty) {
                                        return language['dobValidation'];
                                      }
                                    }),
                              ),
                            ),
                          ),
                          SizedBox(height: deviceWidth * 0.03),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top: deviceWidth * 0.01,
                      left: deviceWidth * 0.02,
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                            fillColor: MaterialStateProperty.all(Colors.green),
                            side: BorderSide(color: Colors.grey),
                            value: agreed,
                            onChanged: (val) {
                              setState(() {
                                agreed = val!;
                              });
                            }),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              agreed = !agreed;
                            });
                          },
                          child: RichText(
                              text: TextSpan(
                                  text: language['iAgree'],
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2
                                      ?.copyWith(
                                        fontSize: textScaleFactor * 13.5,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.grey,
                                      ),
                                  children: [
                                TextSpan(
                                    recognizer: new TapGestureRecognizer()
                                      ..onTap = () {
                                        push(context,
                                            NamedRoute.legalTermsScreen);
                                        hideKeyBoard(context);
                                      },
                                    text: language['termsOfServices'],
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline2
                                        ?.copyWith(
                                          fontSize: textScaleFactor * 13.5,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.blue,
                                        ))
                              ])),
                        )
                      ],
                    ),
                  ),
                  buildRaisedButton(
                    deviceWidth * 0.9,
                    deviceWidth * 0.12,
                    isLoading ? () {} : formSubmit,
                    isLoading
                        ? circularForButton(deviceWidth * 0.05)
                        : Text(
                            language['saveAndNext'],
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
                ],
              ),
              SizedBox(height: deviceWidth * 0.03)
            ],
          ),
        ),
      ),
    );
  }
}
