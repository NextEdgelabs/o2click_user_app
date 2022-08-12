import 'dart:convert';
import 'dart:io';

import 'package:email_validator/email_validator.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/colors.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/commonWidgets/dialog_Box.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/workOrderModule/models/work_order_model.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';

import '../../authModule/model/userModel.dart';
import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/raised_button.dart';
import '../../fontSizes.dart';
import '../../navigation/navigators.dart';
import '../../navigation/routes.dart';

class WorkOrderSummaryScreen extends StatefulWidget {
  WorkOrderSummaryScreen({required this.args});
  final WorkOrderSummaryScreenArguments args;
  @override
  State<WorkOrderSummaryScreen> createState() => _WorkOrderSummaryScreenState();
}

class _WorkOrderSummaryScreenState extends State<WorkOrderSummaryScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isSendingRequest = false;
  bool agreed = false;
  num SGSTAmount = 0;
  num CGSTAmount = 0;
  num totalAmount = 0;
  WorkOrder? placedServiceRequest;
  late UserModal user;

  priceSummaryContainer() {
    return Container(
      width: dW,
      padding: EdgeInsets.symmetric(horizontal: dW * 0.04, vertical: dW * 0.03),
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(width: 1, color: Colors.grey.withOpacity(0.12)),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                offset: Offset(0, 6),
                color: Colors.grey.withOpacity(0.25),
                spreadRadius: 2,
                blurRadius: 5)
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Payment Details",
              style: Theme.of(context).textTheme.headline2!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: tS * 18,
                  )),
          Padding(
            padding: EdgeInsets.only(top: dW * 0.02),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Service Charges',
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                          fontSize: tS * 14,
                        )),
                Container(
                  width: dW * 0.18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(":",
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 14,
                                  )),
                      Container(
                        width: dW * 0.15,
                        child: FittedBox(
                          alignment: Alignment.centerRight,
                          fit: BoxFit.scaleDown,
                          child: Text(
                              '\u20b9 ${widget.args.service.price['normal'].toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 14,
                                  )),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (widget.args.isExpressDelivery)
            Padding(
              padding: EdgeInsets.only(top: dW * 0.02),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Express Service',
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: greenPrimary,
                            fontWeight: FontWeight.w400,
                            fontSize: tS * 14,
                          )),
                  Container(
                    width: dW * 0.18,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(":",
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: greenPrimary,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * 14,
                                    )),
                        Container(
                          width: dW * 0.15,
                          child: FittedBox(
                            alignment: Alignment.centerRight,
                            fit: BoxFit.scaleDown,
                            child: Text(
                                '\u20b9 ${(widget.args.service.price['express'] - widget.args.service.price['normal']).toStringAsFixed(2)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: greenPrimary,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * 14,
                                    )),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: EdgeInsets.only(top: dW * 0.02),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('SGST',
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                          fontSize: tS * 14,
                        )),
                Container(
                  width: dW * 0.18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(":",
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 14,
                                  )),
                      Container(
                        width: dW * 0.15,
                        child: FittedBox(
                          alignment: Alignment.centerRight,
                          fit: BoxFit.scaleDown,
                          child: Text('\u20b9 ${SGSTAmount.toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 14,
                                  )),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.only(top: dW * 0.02),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('CGST',
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                          fontSize: tS * 14,
                        )),
                Container(
                  width: dW * 0.18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(":",
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 14,
                                  )),
                      Container(
                        width: dW * 0.15,
                        child: FittedBox(
                          alignment: Alignment.centerRight,
                          fit: BoxFit.scaleDown,
                          child: Text('\u20b9 ${CGSTAmount.toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 14,
                                  )),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(thickness: 1, color: Colors.grey.withOpacity(0.6)),
          Padding(
            padding: EdgeInsets.only(top: dW * 0.02),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total',
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w400,
                          fontSize: tS * 14,
                        )),
                Container(
                  width: dW * 0.18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(":",
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 14,
                                  )),
                      Container(
                        width: dW * 0.15,
                        child: FittedBox(
                          alignment: Alignment.centerRight,
                          fit: BoxFit.scaleDown,
                          child: Text(
                              '\u20b9 ${totalAmount.toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 14,
                                  )),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  createWorkOrder() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    if (!agreed) {
      showSnackbar("Mark the checkbox to agree Terms of Services", Colors.red);
      return;
    }
    bool isAddressAvaiable =
        user.addresses.indexWhere((a) => a.isDefault) != -1;
    if (!isAddressAvaiable) {
      showSnackbar("Please add your address", Colors.red);
      return;
    }

    setState(() {
      isSendingRequest = true;
    });

    if (placedServiceRequest == null) {
      Map<String, String> serviceBody = widget.args.body;
      Map<String, String> files = widget.args.files;
      serviceBody['amount'] = totalAmount.toString();
      final response =
          await Provider.of<WorkOrderProvider>(context, listen: false)
              .createWorkOrder(
                  serviceBody: serviceBody,
                  files: files,
                  accessToken: user.accessToken);
      if (response['success']) {
        placedServiceRequest = response['result'];
        // push(context, NamedRoute.doneScreen);
        push(context, NamedRoute.paymentScreen,
            arguments: PaymentScreenArguments(
                amount: totalAmount,
                rayzorPayId: Provider.of<AuthProvider>(context, listen: false)
                    .razorPayId,
                rzpOrderId: placedServiceRequest!.rzpOrderId,
                workOrder: placedServiceRequest!,
                user: user));
      } else {
        showSnackbar(response['message'], Colors.red);
      }
    } else {
      push(context, NamedRoute.paymentScreen,
          arguments: PaymentScreenArguments(
              amount: totalAmount,
              rayzorPayId:
                  Provider.of<AuthProvider>(context, listen: false).razorPayId,
              rzpOrderId: placedServiceRequest!.rzpOrderId,
              workOrder: placedServiceRequest!,
              user: user));
    }
    setState(() {
      isSendingRequest = false;
    });
  }

  showDialogueBox() async {
    customDialogBox(
      okBtnPress: () {
        Navigator.pop(context);
        Navigator.pop(context);

        return true;
      },
      cancelBtnPress: () {
        Navigator.pop(context);
        return false;
      },
      context: context,
      contentStyle: TextStyle(fontSize: tS * 15),
      title: 'Alert!',
      titleStyle: TextStyle(fontSize: tS * 20, fontWeight: FontWeight.w500),
      content: 'Are you sure you want to discard this purchase?',
      okBtnText: 'Yes',
      cancelBtnText: 'No',
      okBtnStyle: TextStyle(color: Theme.of(context).primaryColor),
      cancelBtnStyle: TextStyle(color: Theme.of(context).primaryColor),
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

  Address? getDefaultAddress() {
    int i = user.addresses.indexWhere((element) => element.isDefault);
    if (i != -1) {
      return user.addresses[i];
    } else
      return null;
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    num selectedServiceAmount = (widget.args.isExpressDelivery
        ? widget.args.service.price['express']
        : widget.args.service.price['normal']);
    SGSTAmount = (selectedServiceAmount *
            Provider.of<AuthProvider>(context).tax['SGST']) /
        100;
    CGSTAmount = (selectedServiceAmount *
            Provider.of<AuthProvider>(context).tax['CGST']) /
        100;
    totalAmount = selectedServiceAmount + SGSTAmount + CGSTAmount;
    user = Provider.of<AuthProvider>(context).user;
    Address? defaultAddress = getDefaultAddress();

    return WillPopScope(
      onWillPop: () async {
        if (placedServiceRequest != null) {
          showDialogueBox();
          return false;
        } else {
          return true;
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0.2,
          title: Text('Summary',
              style: Theme.of(context).textTheme.headline2!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: tS * 17,
                  )),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
          child: Column(
            children: [
              Expanded(
                  child: SizedBox(
                child: SingleChildScrollView(
                    child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: dW * 0.05),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                            height: dW * 0.17,
                            width: dW * 0.31,
                            decoration: BoxDecoration(
                                border: Border.all(
                                    width: 1,
                                    color: Theme.of(context).primaryColor),
                                borderRadius: BorderRadius.circular(7)),
                            child: widget.args.service.imageUrl != ''
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(7),
                                    child: Image.network(
                                        widget.args.service.imageUrl,
                                        fit: BoxFit.cover),
                                  )
                                : ClipRRect(
                                    borderRadius: BorderRadius.circular(7),
                                    child: Image.asset(
                                        'assets/placeholders/placeholder.jpg',
                                        fit: BoxFit.cover),
                                  )),
                        Padding(
                          padding: EdgeInsets.only(left: dW * 0.04),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${widget.args.service.name} Service',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2
                                      ?.copyWith(
                                        fontSize: tS * headline16,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      )),
                              Padding(
                                padding: EdgeInsets.only(top: dW * 0.015),
                                child: Text(
                                    "\u20b9${widget.args.service.price['normal']}",
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline2
                                        ?.copyWith(
                                          fontSize: tS * headline12,
                                          fontWeight: FontWeight.w500,
                                          color: Theme.of(context).primaryColor,
                                        )),
                              )
                            ],
                          ),
                        )
                      ],
                    ),
                    Padding(
                      padding:
                          EdgeInsets.only(bottom: dW * 0.02, top: dW * 0.1),
                      child: priceSummaryContainer(),
                    ),
                    Container(
                        margin: EdgeInsets.only(top: dW * 0.03),
                        width: dW,
                        child: Column(
                          children: [
                            Text(
                                'Review your service details and address to avoid cancellations',
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2
                                    ?.copyWith(
                                      fontSize: tS * 13,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.black,
                                    )),
                          ],
                        )),
                    Padding(
                      padding:
                          EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.03),
                      child: Divider(
                          thickness: 0.7, color: Colors.grey.withOpacity(0.5)),
                    ),
                    defaultAddress != null
                        ? Row(
                            children: [
                              SvgPicture.asset(
                                  'assets/svgIcons/location_icon.svg',
                                  height: dW * 0.06),
                              Text('  ${defaultAddress.type}  ',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2
                                      ?.copyWith(
                                        fontSize: tS * headline14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black,
                                      )),
                              Container(
                                width: dW * 0.5,
                                child: Text(getFullAddress(defaultAddress),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline2
                                        ?.copyWith(
                                          fontSize: tS * headline12,
                                          fontWeight: FontWeight.w200,
                                          color: Colors.black,
                                        )),
                              ),
                              Spacer(),
                              GestureDetector(
                                onTap: () => push(
                                    context, NamedRoute.selectAddressScreen),
                                child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: dW * 0.022,
                                        vertical: dW * 0.01),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(
                                            color:
                                                Theme.of(context).primaryColor,
                                            width: 1),
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                    child: Text("Change",
                                        style: Theme.of(context)
                                            .textTheme
                                            .headline2!
                                            .copyWith(
                                              color: Theme.of(context)
                                                  .primaryColor,
                                              fontWeight: FontWeight.w500,
                                              fontSize: tS * headline12,
                                            ))),
                              )
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add,
                                  color: Theme.of(context).primaryColor,
                                  size: dW * 0.04),
                              GestureDetector(
                                onTap: () => push(
                                    context, NamedRoute.selectAddressScreen),
                                child: Text(' Add address',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline2
                                        ?.copyWith(
                                          fontSize: tS * headline16,
                                          fontWeight: FontWeight.w500,
                                          color: Theme.of(context).primaryColor,
                                        )),
                              ),
                            ],
                          )
                  ],
                )),
              )),
              Padding(
                padding: EdgeInsets.symmetric(vertical: dW * 0.03),
                child: Column(children: [
                  Row(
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
                        onTap: () => push(context, NamedRoute.legalTermsScreen),
                        child: RichText(
                            text: TextSpan(
                                text: "I agree to the ",
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2
                                    ?.copyWith(
                                      fontSize: tS * headline12,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey,
                                    ),
                                children: [
                              TextSpan(
                                  text: "Terms of Services*",
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2
                                      ?.copyWith(
                                        fontSize: tS * headline12,
                                        fontWeight: FontWeight.w400,
                                        color: Colors.blue,
                                      ))
                            ])),
                      )
                    ],
                  ),
                  buildRaisedButton(
                    dW,
                    dW * 0.12,
                    () {
                      createWorkOrder();
                    },
                    isSendingRequest
                        ? circularForButton(dW * 0.05)
                        : Text(
                            'Pay \u20b9 ${totalAmount.toStringAsFixed(2)}',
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
                  )
                ]),
              )
            ],
          ),
        ),
      ),
    );
  }
}
