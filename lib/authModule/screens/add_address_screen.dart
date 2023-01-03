import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/common_widgets.dart';
import 'package:provider/provider.dart';

import '../../commonWidgets/circular_loader.dart';
import '../../commonWidgets/raised_button.dart';
import '../../fontSizes.dart';
import '../../navigation/navigators.dart';
import '../model/userModel.dart';
import '../providers/authProvider.dart';

class AddAddressScreen extends StatefulWidget {
  AddAddressScreen({this.addressToUpdate});
  Address? addressToUpdate;

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;
  bool isSavingAddress = false;
  String selectedType = '';
  final buildingController = new TextEditingController();
  final areaController = new TextEditingController();
  final pincodeController = new TextEditingController();
  final cityController = new TextEditingController();
  final stateController = new TextEditingController();
  final landMarkController = new TextEditingController();
  final _formKey = GlobalKey<FormState>();
  List typesOfAddress = ['Home', 'Office', 'Other'];
  Map language = {};

  Timer? _debounce;

  getLanguage(String type) {
    return type == 'Home'
        ? language['home']
        : type == 'Office'
            ? language['office']
            : language['other'];
  }

  customTypeContainer(String type) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedType = type;
        });
      },
      child: Container(
          margin: EdgeInsets.only(right: dW * 0.03),
          padding:
              EdgeInsets.symmetric(horizontal: dW * 0.02, vertical: dW * 0.02),
          decoration: BoxDecoration(
              color: selectedType == type
                  ? Theme.of(context).primaryColor
                  : Colors.white,
              border:
                  Border.all(color: Theme.of(context).primaryColor, width: 1),
              borderRadius: BorderRadius.circular(10)),
          child: Row(
            children: [
              SvgPicture.asset(
                type == 'Home'
                    ? 'assets/svgIcons/home_icon_thick.svg'
                    : type == 'Office'
                        ? 'assets/svgIcons/office_address_icon.svg'
                        : 'assets/svgIcons/other_address_icon.svg',
                color: selectedType == type
                    ? Colors.white
                    : Theme.of(context).primaryColor,
                height: dW * 0.04,
              ),
              Text('  ' + getLanguage(type),
                  style: Theme.of(context).textTheme.headline5!.copyWith(
                      fontSize: tS * headline12,
                      color: selectedType == type
                          ? Colors.white
                          : Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w500)),
            ],
          )),
    );
  }

  customTextField({
    double? width,
    required TextEditingController controller,
    required String hintText,
    TextInputType? textInputType,
    int? maxLength,
    TextCapitalization? textCapitalization,
    required String? Function(String?)? validator,
    String? Function(String?)? onChanged,
  }) {
    return Container(
      width: width,
      child: TextFormField(
        // inputFormatters: [
        //   FilteringTextInputFormatter.digitsOnly
        // ],
        maxLength: maxLength,
        style: TextStyle(
            fontSize: tS * headline14,
            letterSpacing: .30,
            fontWeight: FontWeight.w600),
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
        keyboardType:
            textInputType != null ? textInputType : TextInputType.text,
        maxLines: null,
        onChanged: onChanged,
        validator: validator,
      ),
    );
  }

  setInitialData() async {
    // final user = Provider.of<AuthProvider>(context, listen: false).user;
    selectedType = widget.addressToUpdate!.type;
    buildingController.text = widget.addressToUpdate!.residence ?? '';
    areaController.text = widget.addressToUpdate!.area ?? '';
    pincodeController.text = widget.addressToUpdate!.pincode;
    cityController.text = widget.addressToUpdate!.city;
    stateController.text = widget.addressToUpdate!.state;
    landMarkController.text = widget.addressToUpdate!.landmark ?? '';
  }

  manageAddress() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (widget.addressToUpdate == null) {
      if (selectedType == '') {
        showSnackbar('Please select the type of address', Colors.red);
        return;
      }
      if (user.addresses.isNotEmpty) {
        for (int i = 0; i < user.addresses.length; i++) {
          if (user.addresses[i].type != 'Other' &&
              user.addresses[i].type == selectedType) {
            showSnackbar('$selectedType ${language['addressAlreadyExists']}',
                Colors.red);
            return;
          }
        }
      }
    }

    setState(() {
      isSavingAddress = true;
    });
    // String fullAddress = '';
    // if (buildingController.text.trim().isNotEmpty) {
    //   fullAddress += buildingController.text.trim() + ', ';
    // }
    // if (areaController.text.trim().isNotEmpty) {
    //   fullAddress += areaController.text.trim() + ', ';
    // }
    // if (cityController.text.trim().isNotEmpty) {
    //   fullAddress += cityController.text.trim() + ', ';
    // }
    // if (stateController.text.trim().isNotEmpty) {
    //   fullAddress += stateController.text.trim() + ', ';
    // }
    // if (pincodeController.text.trim().isNotEmpty) {
    //   fullAddress += pincodeController.text.trim();
    // }
    // if (landMarkController.text.trim().isNotEmpty) {
    //   fullAddress += ', ' + landMarkController.text.trim();
    // }

    Map<String, String> userBody = {
      "address": json.encode(
        {
          // "index": widget.addressToUpdate != null
          //     ? widget.addressToUpdate!.index
          //     : user.addresses != null
          //         ? user.addresses!.length + 1
          //         : 1,
          "id":
              widget.addressToUpdate != null ? widget.addressToUpdate!.id : '',
          "isDefault": user.addresses.isEmpty,
          "type": selectedType,
          if (buildingController.text.trim().isNotEmpty)
            "residence": buildingController.text.trim(),
          if (areaController.text.trim().isNotEmpty)
            "area": areaController.text.trim(),
          "city": cityController.text.trim(),
          "state": stateController.text.trim(),
          "pincode": pincodeController.text.trim(),
          if (landMarkController.text.trim().isNotEmpty)
            "landmark": landMarkController.text.trim()
        },
      ),
      // "setDefault": "false"
      // "update": json.encode(widget.addressToUpdate != null ? true : false)
    };

    final response = await Provider.of<AuthProvider>(context, listen: false)
        .manageAddress(
            userBody: userBody,
            accessToken: user.accessToken,
            addressUpdate: widget.addressToUpdate != null);
    if (response['success']) {
      pop(context);
      showSnackbar(response['message'], Theme.of(context).primaryColor);
    } else {
      showSnackbar(response['message'], Colors.red);
    }
    setState(() {
      isSavingAddress = false;
    });
  }

  getCityState() {
    try {
      if (_debounce?.isActive ?? false) _debounce!.cancel();
      _debounce = Timer(const Duration(milliseconds: 200), () async {
        // setState(() {
        //   loadCityState = true;
        // });
        final response = await Provider.of<AuthProvider>(context, listen: false)
            .getCityStateData(pincodeController.text);
        if (response != null) {
          cityController.text = response['city'];
          stateController.text = response['state'];
        } else {
          showSnackbar('Invalid Pincode', Colors.red);
        }
        // setState(() {
        //   loadCityState = false;
        // });
      });
    } catch (e) {
      print(e);
      // setState(() {
      //   loadCityState = false;
      // });
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.addressToUpdate != null) setInitialData();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: customAppBar(context: context, text: "Add Address"),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SizedBox(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: dW * 0.06),
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: dW * 0.015, top: dW * 0.0),
                          child: Text(language['pincode'] + '*',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline5!
                                  .copyWith(
                                      fontSize: tS * headline14,
                                      color: Colors.black.withOpacity(0.7),
                                      fontWeight: FontWeight.w400)),
                        ),
                        customTextField(
                            controller: pincodeController,
                            maxLength: 6,
                            textInputType: TextInputType.number,
                            hintText: language['pincodeHint'],
                            validator: (val) {
                              if (val!.isEmpty || val == '') {
                                return language['pincodeEmptyValidation'];
                              }
                              if (val.length != 6) {
                                return language['pincodeInvalidValidation'];
                              }
                            },
                            onChanged: (val) {
                              if (val!.length == 6) {
                                getCityState();
                                return;
                              } else {
                                cityController.text = '';
                                stateController.text = '';
                                return;
                              }
                            }),
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: dW * 0.015, top: dW * 0.03),
                          child: Text(language['flatNo&etc'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline5!
                                  .copyWith(
                                      fontSize: tS * headline14,
                                      color: Colors.black.withOpacity(0.7),
                                      fontWeight: FontWeight.w400)),
                        ),
                        customTextField(
                            controller: buildingController,
                            textCapitalization: TextCapitalization.words,
                            hintText: '',
                            validator: null),
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: dW * 0.015, top: dW * 0.03),
                          child: Text(language['area'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline5!
                                  .copyWith(
                                      fontSize: tS * headline14,
                                      color: Colors.black.withOpacity(0.7),
                                      fontWeight: FontWeight.w400)),
                        ),
                        customTextField(
                            controller: areaController,
                            textCapitalization: TextCapitalization.words,
                            hintText: '',
                            validator: null),
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: dW * 0.015, top: dW * 0.03),
                          child: Text(language['landmark'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline5!
                                  .copyWith(
                                      fontSize: tS * headline14,
                                      color: Colors.black.withOpacity(0.7),
                                      fontWeight: FontWeight.w400)),
                        ),
                        customTextField(
                            controller: landMarkController,
                            textCapitalization: TextCapitalization.sentences,
                            hintText: '',
                            validator: null),
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: dW * 0.015, top: dW * 0.03),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding:
                                          EdgeInsets.only(bottom: dW * 0.015),
                                      child: Text(language['city'] + '*',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headline5!
                                              .copyWith(
                                                  fontSize: tS * headline14,
                                                  color: Colors.black
                                                      .withOpacity(0.7),
                                                  fontWeight: FontWeight.w400)),
                                    ),
                                    customTextField(
                                        width: dW * 0.44,
                                        controller: cityController,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        hintText: language['cityHint'],
                                        validator: (val) {
                                          if (val!.isEmpty || val == '') {
                                            return language['cityValidation'];
                                          }
                                        }),
                                  ]),
                              Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding:
                                          EdgeInsets.only(bottom: dW * 0.015),
                                      child: Text(language['state'] + '*',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headline5!
                                              .copyWith(
                                                  fontSize: tS * headline14,
                                                  color: Colors.black
                                                      .withOpacity(0.7),
                                                  fontWeight: FontWeight.w400)),
                                    ),
                                    customTextField(
                                        width: dW * 0.44,
                                        controller: stateController,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        hintText: language['stateHint'],
                                        validator: (val) {
                                          if (val!.isEmpty || val == '') {
                                            return language['stateValidation'];
                                          }
                                        }),
                                  ]),
                            ],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: dW * 0.015, top: dW * 0.03),
                          child: Text(language['typeOfAddress'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline5!
                                  .copyWith(
                                      fontSize: tS * headline14,
                                      color: Colors.black.withOpacity(0.7),
                                      fontWeight: FontWeight.w400)),
                        ),
                        Row(
                          children: [
                            ...typesOfAddress
                                .map((type) => customTypeContainer(type))
                          ],
                        ),
                        SizedBox(height: dW * 0.04),
                      ]),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                  top: dW * 0.03,
                  bottom: dW * 0.03,
                  left: dW * 0.04,
                  right: dW * 0.04),
              child: buildRaisedButton(
                dW,
                dW * 0.12,
                () => manageAddress(),
                isSavingAddress
                    ? circularForButton(dW * 0.05)
                    : Text(
                        language['saveAddress'],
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
