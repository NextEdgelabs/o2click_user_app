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
  TextEditingController firstNameController = new TextEditingController();
  TextEditingController lastNameController = new TextEditingController();
  TextEditingController emailNameController = new TextEditingController();
  TextEditingController dobController = new TextEditingController();
  TextEditingController genderController = new TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  final gendersList = ["Male", 'Female', 'Other'];
  DateTime? selectedDate;
  String? gender;
  String? selectedGender;

  formSubmit() async {
    if (selectedGender == null) {
      setState(() {
        selectedGender = '';
      });
      return;
    }
    if (_formKey.currentState!.validate() && genderController.text != "") {
      setState(() {
        isLoading = true;
      });
      String? fcmToken = await FirebaseMessaging.instance.getToken();
      try {
        Map<String, String> userDetails = {
          'userRole': 'Driver',
          "firstName": firstNameController.text,
          "lastName": lastNameController.text,
          "fcmToken": fcmToken!,
          'signInWith': 'Phone',
          "phone": widget.mobileNumber,
          "email": emailNameController.text,
          "dob": dobController.text,
          "gender": selectedGender!,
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

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HomeScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final deviceHeight = MediaQuery.of(context).size.height;
    final deviceWidth = MediaQuery.of(context).size.width;
    final textScaleFactor = MediaQuery.of(context).textScaleFactor;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: deviceWidth * 0.05),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: deviceWidth * 0.08),
                  Container(
                    width: deviceWidth * 0.8,
                    child: Text(
                      'Please enter the details below to continue',
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                            fontSize: textScaleFactor * 17,
                          ),
                    ),
                  ),
                  SizedBox(height: deviceWidth * 0.08),
                  Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.02),
                    constraints: BoxConstraints(maxWidth: deviceWidth * 0.7),
                    child: Text(
                      'First Name',
                      style: Theme.of(context)
                          .textTheme
                          .headline5!
                          .copyWith(fontSize: textScaleFactor * headline12),
                    ),
                  ),
                  Container(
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
                            .copyWith(fontSize: textScaleFactor * headline16),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: deviceWidth * 0.034,
                          vertical: deviceWidth * 0.04,
                        ),
                        hintText: "First Name",
                        counterText: "",
                        fillColor: Colors.grey.shade300,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        filled: true,
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      cursorColor: Colors.black,
                      textCapitalization: TextCapitalization.words,
                      controller: firstNameController,
                      keyboardType: TextInputType.text,
                      maxLines: null,
                      onChanged: (value) {},
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please Enter Your Name';
                        }
                      },
                    ),
                  ),
                  SizedBox(height: deviceWidth * 0.08),
                  Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.02),
                    constraints: BoxConstraints(maxWidth: deviceWidth * 0.7),
                    child: Text(
                      'Last Name',
                      style: Theme.of(context)
                          .textTheme
                          .headline5!
                          .copyWith(fontSize: textScaleFactor * headline12),
                    ),
                  ),
                  Container(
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
                            .copyWith(fontSize: textScaleFactor * headline16),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: deviceWidth * 0.034,
                          vertical: deviceWidth * 0.04,
                        ),
                        hintText: "Last Name",
                        counterText: "",
                        fillColor: Colors.grey.shade300,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        filled: true,
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      cursorColor: Colors.black,
                      textCapitalization: TextCapitalization.words,
                      controller: lastNameController,
                      keyboardType: TextInputType.text,
                      maxLines: null,
                      onChanged: (value) {
                        // widget.setExitValue();
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter your last name';
                        }
                      },
                    ),
                  ),
                  SizedBox(height: deviceWidth * 0.08),
                  Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.02),
                    constraints: BoxConstraints(maxWidth: deviceWidth * 0.7),
                    child: Text(
                      'E-mail',
                      style: Theme.of(context)
                          .textTheme
                          .headline5!
                          .copyWith(fontSize: textScaleFactor * headline12),
                    ),
                  ),
                  Container(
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
                            .copyWith(fontSize: textScaleFactor * headline16),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: deviceWidth * 0.034,
                          vertical: deviceWidth * 0.04,
                        ),
                        hintText: "E-mail",
                        counterText: "",
                        fillColor: Colors.grey.shade300,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        filled: true,
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      cursorColor: Colors.black,
                      controller: emailNameController,
                      keyboardType: TextInputType.emailAddress,
                      maxLines: null,
                      onChanged: (value) {
                        // widget.setExitValue();
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter your email address';
                        } else if (!EmailValidator.validate(value)) {
                          return 'Please provide a valid email address';
                        }
                      },
                    ),
                  ),
                  SizedBox(height: deviceWidth * 0.08),
                  Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.02),
                    constraints: BoxConstraints(maxWidth: deviceWidth * 0.7),
                    child: Text(
                      'DOB',
                      style: Theme.of(context)
                          .textTheme
                          .headline5!
                          .copyWith(fontSize: textScaleFactor * headline12),
                    ),
                  ),
                  Container(
                    child: InkWell(
                      splashColor: Colors.white,
                      onTap: () {
                        showDatePicker(
                          context: context,
                          firstDate: DateTime(1900),
                          initialDate: DateTime.now(),
                          lastDate: DateTime.now(),
                          initialEntryMode: DatePickerEntryMode.calendarOnly,
                        ).then((date) {
                          if (date != null) {
                            setState(() {
                              selectedDate = date;
                              dobController.text = DateFormat('dd-MMM-yyyy')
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
                                      fontSize: textScaleFactor * headline16),
                              contentPadding: EdgeInsets.symmetric(
                                  vertical: deviceWidth * 0.04,
                                  horizontal: deviceWidth * 0.034),
                              hintText: "DOB",
                              fillColor: Colors.grey.shade300,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
                              ),
                              disabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              filled: true,
                              focusedErrorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(30),
                                borderSide:
                                    BorderSide(color: Colors.grey.shade300),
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
                            textCapitalization: TextCapitalization.words,
                            controller: dobController,
                            keyboardType: TextInputType.text,
                            onChanged: (value) {
                              // widget.setExitValue();
                            },
                            validator: (value) {
                              if (value!.isEmpty) {
                                return 'Please enter your DOB';
                              }
                            }),
                      ),
                    ),
                  ),
                  SizedBox(height: deviceWidth * 0.08),
                  Container(
                    margin: EdgeInsets.only(bottom: deviceWidth * 0.02),
                    constraints: BoxConstraints(maxWidth: deviceWidth * 0.7),
                    child: Text(
                      'Gender',
                      style: Theme.of(context)
                          .textTheme
                          .headline5!
                          .copyWith(fontSize: textScaleFactor * headline12),
                    ),
                  ),
                  Container(
                    height: deviceWidth * 0.13,
                    padding: EdgeInsets.symmetric(
                      horizontal: deviceWidth * 0.03,
                      vertical: deviceHeight * 0.005,
                    ),
                    // margin: EdgeInsets.only(
                    //   bottom: deviceHeight * 0.02,
                    // ),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      border: Border.all(width: 1, color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton(
                        // isDense: true,
                        value: gender,
                        isExpanded: true,
                        iconSize: 25,
                        iconEnabledColor: Colors.black,
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: genderController.text.isNotEmpty
                              ? Colors.black
                              : Colors.black45,
                        ),
                        hint: Text(
                          'Select your gender',
                          style: Theme.of(context)
                              .textTheme
                              .headline5!
                              .copyWith(fontSize: textScaleFactor * 14),
                        ),
                        // borderRadius: BorderRadius.circular(10),
                        items: gendersList.map(
                          (item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Text(
                                item,
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.black,
                                      fontSize: textScaleFactor * 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            );
                          },
                        ).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedGender = value.toString();
                            gender = value.toString();
                            genderController.text = gender!;
                          });
                        },
                      ),
                    ),
                  ),
                  if (selectedGender == '')
                    Container(
                      margin: EdgeInsets.symmetric(
                          horizontal: deviceWidth * 0.04,
                          vertical: deviceWidth * 0.02),
                      child: Text(
                        "Please choose your gender",
                        style: TextStyle(
                            color: Colors.red, fontSize: textScaleFactor * 12),
                      ),
                    ),
                  SizedBox(height: deviceWidth * 0.1),
                  buildRaisedButton(
                    deviceWidth,
                    deviceWidth * 0.12,
                    isLoading ? () {} : formSubmit,
                    isLoading
                        ? circularForButton(deviceWidth)
                        : Text(
                            'Continue',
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
                  SizedBox(height: deviceWidth * 0.08)
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
