import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../../commonFunctions.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../commonWidgets/raised_button.dart';
import '../../fontSizes.dart';
import '../../navigation/navigators.dart';

class SelectAddressScreen extends StatefulWidget {
  const SelectAddressScreen({Key? key}) : super(key: key);

  @override
  State<SelectAddressScreen> createState() => _SelectAddressScreenState();
}

class _SelectAddressScreenState extends State<SelectAddressScreen> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;
  bool isSubmitting = false;
  Address? selectedAddress;
  late UserModal user;

  updateProfile() async {
    if (selectedAddress == null) {
      showSnackbar('You haven\'t selected any address', Colors.red);
      return;
    }
    //address encoding not required
    setState(() {
      isSubmitting = true;
    });
    user = Provider.of<AuthProvider>(context, listen: false).user;
    Map<String, String> userBody = {
      "currentAddress": json.encode({
        "isDefault": selectedAddress!.isDefault,
        "type": selectedAddress!.type,
        if (selectedAddress!.residence != null)
          "residence": selectedAddress!.residence,
        if (selectedAddress!.area != null) "area": selectedAddress!.area,
        "city": selectedAddress!.city,
        "state": selectedAddress!.state,
        "pincode": selectedAddress!.pincode,
        if (selectedAddress!.landmark != null)
          "landmark": selectedAddress!.landmark,
      })
    };
    final response = await Provider.of<AuthProvider>(context, listen: false)
        .updateProfile(userBody: userBody, accessToken: user.accessToken);
    if (response['success']) {
      pop(context);
      showSnackbar(response['message'], Theme.of(context).primaryColor);
    } else {
      showSnackbar(response['message'], Colors.red);
    }
    setState(() {
      isSubmitting = false;
    });
  }

  customAddressTile(Address address) {
    return Padding(
      padding: EdgeInsets.only(bottom: dW * 0.04),
      child: Container(
        width: dW,
        padding: EdgeInsets.all(dW * 0.03),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 1, color: Colors.grey.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                  offset: Offset(0, 2),
                  color: Colors.black12,
                  spreadRadius: 0,
                  blurRadius: 2)
            ]),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    setDefaultAddress(address.id);
                  });
                },
                child: Container(
                  width: dW,
                  color: Colors.white,
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SvgPicture.asset(
                          address.isDefault
                              ? 'assets/svgIcons/selected_bullet_icon.svg'
                              : 'assets/svgIcons/unselected_bullet_icon.svg',
                          height: dW * 0.06,
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                left: dW * 0.03, right: dW * 0.04),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user.fullName,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline2!
                                        .copyWith(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w500,
                                          fontSize: tS * 16,
                                        )),
                                Padding(
                                  padding: EdgeInsets.only(top: 7, bottom: 6),
                                  child: Row(
                                    children: [
                                      SvgPicture.asset(
                                        address.type == 'Home'
                                            ? 'assets/svgIcons/home_icon_thick.svg'
                                            : address.type == 'Office'
                                                ? 'assets/svgIcons/office_address_icon.svg'
                                                : 'assets/svgIcons/other_address_icon.svg',
                                        color: Theme.of(context).primaryColor,
                                        height: dW * 0.04,
                                      ),
                                      Text('  ${address.type}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headline2!
                                              .copyWith(
                                                color: Theme.of(context)
                                                    .primaryColor,
                                                fontWeight: FontWeight.w500,
                                                fontSize: tS * headline14,
                                              ))
                                    ],
                                  ),
                                ),
                                Text(getFullAddress(address),
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline2!
                                        .copyWith(
                                          color: Colors.black.withOpacity(0.8),
                                          fontWeight: FontWeight.w400,
                                          fontSize: tS * headline14,
                                        ))
                              ],
                            ),
                          ),
                        ),
                      ]),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => push(context, NamedRoute.addAddressScreen,
                  arguments: address),
              child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: dW * 0.022, vertical: dW * 0.01),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(
                          color: Theme.of(context).primaryColor, width: 1),
                      borderRadius: BorderRadius.circular(10)),
                  child: Text("Edit",
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w500,
                            fontSize: tS * headline12,
                          ))),
            )
          ],
        ),
      ),
    );
  }

  String getFullAddress(Address addressModel) {
    String address = '';
    if (addressModel.residence != null)
      address += addressModel.residence! + ', ';
    if (addressModel.area != null) address += addressModel.area! + ', ';
    address += addressModel.city + ', ';
    address += addressModel.state + ', ';
    address += addressModel.pincode;
    if (addressModel.landmark != null) address += ', ' + addressModel.landmark!;
    return address;
  }

  setDefaultAddress(String addressId) async {
    Map<String, String> userBody = ({
      "addressId": addressId,
      "setDefault": "true",
    });

    final response = await Provider.of<AuthProvider>(context, listen: false)
        .setDefaultAddress(userBody: userBody, accessToken: user.accessToken);
    if (response['success']) {
      // pop(context);
      showSnackbar(response['message'], Colors.green);
    } else {
      showSnackbar(response['message'], Colors.red);
    }
  }

  setCurrentAddress() async {
    user = Provider.of<AuthProvider>(context, listen: false).user;
    // selectedAddress =
    //     user.addresses.firstWhere((address) => address.isDefault, orElse: null);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    setCurrentAddress();
    print(user.addresses);
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    user = Provider.of<AuthProvider>(context).user;
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: customAppBar(context: context, text: "Select Address"),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
          child: Column(
            children: [
              Expanded(
                child: SizedBox(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(height: dW * 0.02),
                        if (user.addresses.isEmpty)
                          Center(
                            child: Text("You haven't added any address yet",
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.grey.withOpacity(0.7),
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline14,
                                    )),
                          ),
                        if (user.addresses.isNotEmpty)
                          ...user.addresses
                              .map((address) => customAddressTile(address))
                              .toList()
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                    top: dW * 0.03,
                    bottom: dW * (Platform.isIOS ? 0.05 : 0.03)),
                child: buildRaisedButton(
                  dW,
                  dW * 0.12,
                  () => push(context, NamedRoute.addAddressScreen),
                  isSubmitting
                      ? circularForButton(dW * 0.05)
                      : Text(
                          'Add New Address',
                          style:
                              Theme.of(context).textTheme.headline2?.copyWith(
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
        ));
  }
}
