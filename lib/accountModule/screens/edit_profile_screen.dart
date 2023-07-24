// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/colors.dart';
import 'package:o2click/commonWidgets/bottom_aligned_widget.dart';
import 'package:o2click/commonWidgets/gallery_or_cam_bottom_sheet.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:provider/provider.dart';

import '../../commonFunctions.dart';
import '../../commonWidgets/custom_text_field.dart';
import '../../fontSizes.dart';
import '../../navigation/routes.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({Key? key}) : super(key: key);

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  late UserModal user;
  bool isUpdating = false;

  final GlobalKey<FormState> _formKey = GlobalKey();
  final nameController = new TextEditingController();
  final phoneController = new TextEditingController();
  final emailController = new TextEditingController();
  final addressController = new TextEditingController();

  final nameFocus = new FocusNode();
  final phoneFocus = new FocusNode();
  final emailFocus = new FocusNode();

  String? selectedProfilePic;

  Map language = {};

  getInitialData() async {
    user = Provider.of<AuthProvider>(context, listen: false).user;
    nameController.text = user.fullName;
    phoneController.text = user.phone;
    emailController.text = user.email;
  }

  bool get isDataChanged =>
      user.fullName != nameController.text ||
      user.phone != phoneController.text ||
      user.email != emailController.text ||
      selectedProfilePic != null;

  Widget customTextField(
      {TextEditingController? controller,
      bool readOnly = false,
      String? initialValue,
      Function? onTap,
      required String hintText,
      TextInputType? textInputType,
      FocusNode? focusNode,
      TextCapitalization? textCapitalization,
      String? Function(String?)? validator}) {
    return Container(
      decoration: BoxDecoration(
        // color: lightPrimaryColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              onTap: () => onTap != null ? onTap() : null,
              readOnly: readOnly,
              initialValue: initialValue,
              style: TextStyle(
                  fontSize: tS * headline14, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                hintStyle: Theme.of(context).textTheme.headline5!.copyWith(
                    fontSize: tS * headline14,
                    color: Colors.black.withOpacity(0.4),
                    fontWeight: FontWeight.w500),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: dW * 0.034,
                  vertical: dW * 0.03,
                ),
                hintText: hintText,
                counterText: "",
                fillColor: lightPrimaryColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.circular(10),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                filled: true,
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              cursorColor: Colors.black,
              textCapitalization: textCapitalization != null
                  ? textCapitalization
                  : TextCapitalization.none,
              controller: controller,
              focusNode: focusNode,
              keyboardType:
                  textInputType != null ? textInputType : TextInputType.text,
              maxLines: null,
              onChanged: (value) {
                setState(() {});
              },
              validator: validator,
            ),
          ),
          if (controller != null)
            GestureDetector(
                onTap: readOnly
                    ? () => push(context, NamedRoute.loginScreen,
                                arguments:
                                    LoginScreenArguments(changeNumber: true))
                            .then((value) {
                          if (value != null) {
                            setState(() {
                              phoneController.text = value;
                            });
                          }
                        })
                    : () => focusNode!.requestFocus(),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 7),
                  child: SvgPicture.asset('assets/svgIcons/edit_icon.svg'),
                ))
        ],
      ),
    );
  }

  pickProfilePic(ImageSource source) async {
    final img = await pickImage(source);
    if (img != null) {
      final response = await cropImage(img.path);
      if (response != null) {
        setState(() {
          selectedProfilePic = response;
        });
      }
    }
  }

  updateProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isUpdating = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    Map<String, String> userBody = {
      "fullName": nameController.text.trim(),
      "email": emailController.text.trim(),
      "phone": phoneController.text.trim(),
      "address": addressController.text.trim(),
      if (selectedProfilePic != null) "avatar": selectedProfilePic!
    };
    final response = await Provider.of<AuthProvider>(context, listen: false)
        .updateProfile(userBody: userBody, accessToken: user.accessToken);
    if (response['success']) {
      pop(context);
      showSnackbar(
          language[response['message']], Theme.of(context).primaryColor);
    } else {
      showSnackbar(language[response['message']], Colors.red);
    }
    setState(() {
      isUpdating = false;
    });
  }

  @override
  void initState() {
    super.initState();

    getInitialData();
  }

  String getFullAddress() {
    Address defaultAddress =
        user.addresses.firstWhere((element) => element.isDefault);

    String address = '';
    if (defaultAddress.residence != null)
      address += defaultAddress.residence! + ', ';
    if (defaultAddress.area != null) address += defaultAddress.area! + ', ';
    address += defaultAddress.city + ', ';
    address += defaultAddress.state + ', ';
    address += defaultAddress.pincode;
    if (defaultAddress.landmark != null)
      address += ', ' + defaultAddress.landmark!;
    return address;
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    user = Provider.of<AuthProvider>(context).user;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    // addressController.text =
    //     default= null ? getFullAddress() : '';
    return GestureDetector(
      onTap: () => hideKeyBoard(context),
      child: Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            elevation: 0.2,
            title: Text(language['editProfile'],
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                      fontSize: tS * 17,
                    )),
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            // actions: [
            //   if (isDataChanged)
            //     GestureDetector(
            //       onTap: () => updateProfile(),
            //       child: Container(
            //         color: Colors.transparent,
            //         padding: EdgeInsets.symmetric(horizontal: 8),
            //         child: isUpdating
            //             ? Container(
            //                 padding: EdgeInsets.symmetric(
            //                   vertical: dW * 0.05,
            //                   horizontal: dW * 0.03,
            //                 ),
            //                 child: circularForButton(dW * 0.04,
            //                     color: Theme.of(context).primaryColor, sW: 2))
            //             : Icon(Icons.check,
            //                 color: Theme.of(context).primaryColor,
            //                 size: dW * 0.07),
            //       ),
            //     )
            // ],
          ),
          body: Container(
            height: dH,
            width: dW,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          SizedBox(height: dW * 0.07),
                          selectedProfilePic != null
                              ? Container(
                                  width: dW * 0.24,
                                  height: dW * 0.24,
                                  decoration:
                                      BoxDecoration(shape: BoxShape.circle),
                                  child: ClipRRect(
                                      borderRadius: BorderRadius.circular(500),
                                      child: Image.file(
                                          File(selectedProfilePic!),
                                          fit: BoxFit.cover)),
                                )
                              : getProfilePic(
                                  context: context,
                                  name: user.fullName,
                                  fontSize: tS * headline28,
                                  radius: dW * 0.24,
                                  avatar: user.avatar,
                                  tS: tS),
                          SizedBox(height: dW * 0.02),
                          GestureDetector(
                            onTap: () => galleryOrCamBottomSheet(pickProfilePic,
                                width: dW, context: context),
                            child: Text(
                                selectedProfilePic != null || user.avatar != ''
                                    ? language['changeProfilePhoto']
                                    : language['uploadProfilePhoto'],
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline14,
                                    )),
                          ),
                          SizedBox(height: dW * 0.1),
                          CustomTextFieldWithLabel(
                            label: language['name'],
                            controller: nameController,
                            focusNode: nameFocus,
                            hintText: language['nameHint'],
                            inputType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
                            // borderColor: greyBorderColor,
                            validator: (String? val) {
                              if (val!.isEmpty) {
                                return language['nameValidation'];
                              }
                            },
                            suffixIcon: Padding(
                              padding: EdgeInsets.only(right: 12.0),
                              child: SvgPicture.asset(
                                'assets/svgIcons/edit_icon.svg',
                                height: 24,
                              ),
                            ),
                            suffixIconConstraints:
                                const BoxConstraints(minWidth: 24),

                            onChanged: (_) => setState(() {}),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: dW * 0.07),
                            child: CustomTextFieldWithLabel(
                              label: language['phoneNumber'],
                              controller: phoneController,
                              focusNode: phoneFocus,
                              hintText: language['phoneNumberHint'],
                              inputType: TextInputType.phone,
                              textCapitalization: TextCapitalization.words,
                              // borderColor: greyBorderColor,
                              maxLength: 10,
                              suffixIcon: Padding(
                                padding: EdgeInsets.only(right: 12.0),
                                child: SvgPicture.asset(
                                  'assets/svgIcons/edit_icon.svg',
                                  height: 24,
                                ),
                              ),
                              suffixIconConstraints:
                                  const BoxConstraints(minWidth: 24),
                              onTap: () {
                                hideKeyBoard(context);
                                push(context, NamedRoute.loginScreen,
                                        arguments: LoginScreenArguments(
                                            changeNumber: true))
                                    .then((value) {
                                  if (value != null) {
                                    setState(() {
                                      phoneController.text = value;
                                    });
                                  }
                                });
                              },
                              validator: (String? val) {
                                if (val!.isEmpty || val == '') {
                                  return language['phoneEmptyValidation'];
                                } else if (val.length < 10) {
                                  return language['phoneInvalidValidation'];
                                }
                              },
                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: dW * 0.07),
                            child: CustomTextFieldWithLabel(
                              label: language['email'],
                              controller: emailController,
                              focusNode: emailFocus,
                              hintText: language['emailHint'],
                              inputType: TextInputType.emailAddress,
                              textCapitalization: TextCapitalization.none,
                              // borderColor: greyBorderColor,
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return language['emailEmptyValidation'];
                                } else if (!EmailValidator.validate(value)) {
                                  return language['emailInvalidValidation'];
                                }
                              },
                              suffixIcon: Padding(
                                padding: EdgeInsets.only(right: 12.0),
                                child: SvgPicture.asset(
                                  'assets/svgIcons/edit_icon.svg',
                                  height: 24,
                                ),
                              ),
                              suffixIconConstraints:
                                  const BoxConstraints(minWidth: 24),

                              onChanged: (_) => setState(() {}),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: dW * 0.07),
                            child: CustomTextFieldWithLabel(
                              label: language['dob'],
                              initValue: DateFormat('dd / MM / yyyy')
                                  .format(user.dob!),
                              hintText: language['dob'],
                              inputType: TextInputType.none,
                              onTap: () => hideKeyBoard(context),
                              readOnly: true,
                              // borderColor: greyBorderColor,
                            ),
                          ),
                          // Padding(
                          //   padding: EdgeInsets.only(bottom: dW * 0.08),
                          //   child: Column(
                          //     crossAxisAlignment: CrossAxisAlignment.start,
                          //     children: [
                          //       Text(language['name'],
                          //           style: Theme.of(context)
                          //               .textTheme
                          //               .headline2!
                          //               .copyWith(
                          //                 color: Colors.grey.withOpacity(0.9),
                          //                 fontWeight: FontWeight.w500,
                          //                 fontSize: tS * 14,
                          //               )),
                          //       customTextField(
                          //           controller: nameController,
                          //           focusNode: nameFocus,
                          //           textCapitalization: TextCapitalization.words,
                          //           hintText: language['nameHint'],
                          //           validator: (val) {
                          //             if (val!.isEmpty || val == '') {
                          //               return language['nameValidation'];
                          //             }
                          //           })
                          //     ],
                          //   ),
                          // ),
                          // Padding(
                          //   padding: EdgeInsets.only(bottom: dW * 0.08),
                          //   child: Column(
                          //     crossAxisAlignment: CrossAxisAlignment.start,
                          //     children: [
                          //       Text(language['phoneNumber'],
                          //           style: Theme.of(context)
                          //               .textTheme
                          //               .headline2!
                          //               .copyWith(
                          //                 color: Colors.grey.withOpacity(0.9),
                          //                 fontWeight: FontWeight.w500,
                          //                 fontSize: tS * 14,
                          //               )),
                          //       customTextField(
                          //           controller: phoneController,
                          //           focusNode: phoneFocus,
                          //           textInputType: TextInputType.phone,
                          //           hintText: language['phoneNumberHint'],
                          //           readOnly: true,
                          //           validator: (val) {
                          //             if (val!.isEmpty || val == '') {
                          //               return language['phoneEmptyValidation'];
                          //             } else if (val.length < 10) {
                          //               return language['phoneInvalidValidation'];
                          //             }
                          //           })
                          //     ],
                          //   ),
                          // ),
                          // Padding(
                          //   padding: EdgeInsets.only(bottom: dW * 0.08),
                          //   child: Column(
                          //     crossAxisAlignment: CrossAxisAlignment.start,
                          //     children: [
                          //       Text(language['email'],
                          //           style: Theme.of(context)
                          //               .textTheme
                          //               .headline2!
                          //               .copyWith(
                          //                 color: Colors.grey.withOpacity(0.9),
                          //                 fontWeight: FontWeight.w500,
                          //                 fontSize: tS * 14,
                          //               )),
                          //       customTextField(
                          //           controller: emailController,
                          //           focusNode: emailFocus,
                          //           textInputType: TextInputType.emailAddress,
                          //           hintText: language['emailHint'],
                          //           validator: (value) {
                          //             if (value!.isEmpty) {
                          //               return language['emailEmptyValidation'];
                          //             } else if (!EmailValidator.validate(
                          //                 value)) {
                          //               return language['emailInvalidValidation'];
                          //             }
                          //           })
                          //     ],
                          //   ),
                          // ),

                          // Padding(
                          //   padding: EdgeInsets.only(bottom: dW * 0.08),
                          //   child: Column(
                          //     crossAxisAlignment: CrossAxisAlignment.start,
                          //     children: [
                          //       Text(language['dob'],
                          //           style: Theme.of(context)
                          //               .textTheme
                          //               .headline2!
                          //               .copyWith(
                          //                 color: Colors.grey.withOpacity(0.9),
                          //                 fontWeight: FontWeight.w500,
                          //                 fontSize: tS * 14,
                          //               )),
                          //       customTextField(
                          //         readOnly: true,
                          //         initialValue: DateFormat('dd / MM / yyyy')
                          //             .format(user.dob!),
                          //         textInputType: TextInputType.none,
                          //         hintText: language['dob'],
                          //       )
                          //     ],
                          //   ),
                          // ),
                          // Padding(
                          //   padding: EdgeInsets.only(bottom: dW * 0.08),
                          //   child: Column(
                          //     crossAxisAlignment: CrossAxisAlignment.start,
                          //     children: [
                          //       Text('Address',
                          //           style: Theme.of(context).textTheme.headline2!.copyWith(
                          //                 color: Colors.grey.withOpacity(0.9),
                          //                 fontWeight: FontWeight.w500,
                          //                 fontSize: tS * 14,
                          //               )),
                          //       customTextField(
                          //           controller: addressController,
                          //           readOnly: true,
                          //           onTap: () =>
                          //               push(context, NamedRoute.selectAddressScreen),
                          //           textCapitalization: TextCapitalization.words,
                          //           hintText: 'Enter your address',
                          //           validator: null)
                          //     ],
                          //   ),
                          // ),
                          SizedBox(height: dH * 0.1),
                        ],
                      ),
                    ),
                  ),
                ),
                if (isDataChanged)
                  BottomAlignedWidget(
                    dW: dW,
                    dH: dH,
                    isLoading: isUpdating,
                    onPressed: updateProfile,
                    buttonText: language['save'],
                  ),
              ],
            ),
          )),
    );
  }
}
