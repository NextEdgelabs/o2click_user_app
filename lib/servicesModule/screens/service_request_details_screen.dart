import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/commonWidgets/dialog_Box.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../colors.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../commonWidgets/raised_button.dart';
import '../../fontSizes.dart';
import '../../navigation/navigators.dart';
import '../models/service_request_model.dart';
import '../providers/service_provider.dart';

class ServiceRequestDetailsScreen extends StatefulWidget {
  ServiceRequestDetailsScreen({required this.args});
  final ServiceRequestDetailsScreenArguments args;

  @override
  State<ServiceRequestDetailsScreen> createState() =>
      _ServiceRequestDetailsScreenState();
}

class _ServiceRequestDetailsScreenState
    extends State<ServiceRequestDetailsScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isSubmittingFeedback = false;
  bool isCancelling = false;
  late ServiceRequest serviceRequest;
  final feedBackController = new TextEditingController();

  getTimeLeftForCancellation() {
    DateTime dateAfter24hrs = serviceRequest.createdAt.add(Duration(hours: 24));

    return getTimeDifferenceText(DateTime.now(), dateAfter24hrs);
  }

  getTimeMultiplier() {
    DateTime dateAfter24hrs = serviceRequest.createdAt.add(Duration(hours: 24));
    num diff = dateAfter24hrs.difference(DateTime.now()).inHours;
    num multiplier = (24 - diff) / 24;
    return multiplier;
  }

  updateServiceRequestStatus(String status) async {
    isCancelling = true;
    setState(() {});
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final serviceBody = {
      "serviceRequestId": widget.args.serviceRequest.id,
      "status": status,
      "roleToUpdate": "Customer"
    };
    final response = await Provider.of<ServiceProvider>(context, listen: false)
        .updateServiceRequestStatus(
            currentStatus: serviceRequest.serviceStatus,
            serviceBody: serviceBody,
            fromHomeScreen: widget.args.fromHomeScreen,
            accessToken: user.accessToken);
    if (response['success']) {
      serviceRequest.serviceStatus = status;
    } else {
      if (response['result'] != null) {
        serviceRequest = response['result'];
        showCannotCancelDialogBox();
      } else
        showSnackbar(response['message'], Colors.red);
    }
    isCancelling = false;
    setState(() {});
  }

  showCannotCancelDialogBox() {
    customDialogBox(
        context: context,
        title: 'Alert!',
        titleStyle: Theme.of(context).textTheme.headline2!.copyWith(
              color: Colors.red,
              fontWeight: FontWeight.w600,
              fontSize: tS * 18,
            ),
        content: 'You cannot cancel service after 24 hours',
        contentStyle: Theme.of(context).textTheme.headline2!.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.w400,
              fontSize: tS * 14,
            ),
        okBtnText: 'OK',
        okBtnPress: () => pop(context),
        okBtnStyle: Theme.of(context).textTheme.headline2!.copyWith(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.w400,
              fontSize: tS * 14,
            ));
  }

  showCustomDialogBox() {
    Platform.isIOS
        ? showCupertinoDialog(
            barrierDismissible: true,
            context: context,
            builder: (context) => CupertinoAlertDialog(
              title: Text('Cancel Service',
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 14,
                      )),
              content: Text('Are you sure you want to cancel the service?',
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 15,
                      )),
              actions: <Widget>[
                CupertinoDialogAction(
                  child: Text(
                    'Don\'t cancel',
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * 14,
                        ),
                  ),
                  onPressed: () => pop(context),
                ),
                CupertinoDialogAction(
                  child: Text(
                    'Cancel Service',
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * 14,
                        ),
                  ),
                  onPressed: () => () {
                    pop(context);
                    updateServiceRequestStatus('Cancelled');
                  },
                ),
              ],
            ),
          )
        : showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              title: Text(
                'Cancel Service',
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.w400,
                      fontSize: tS * 14,
                    ),
              ),
              content: Text('Are you sure you want to cancel the service?',
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 15,
                      )),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          backgroundColor:
                              Theme.of(context).primaryColor.withOpacity(0.2)),
                      onPressed: () => pop(context),
                      child: Text(
                        'Don\'t cancel',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * 14,
                            ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          backgroundColor: Theme.of(context).primaryColor),
                      onPressed: () {
                        pop(context);
                        updateServiceRequestStatus('Cancelled');
                      },
                      child: Text(
                        'Cancel Service',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * 14,
                            ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          );
  }

  cancelServiceContainer() {
    return Padding(
      padding: EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.04),
      child: Container(
        padding:
            EdgeInsets.symmetric(horizontal: dW * 0.05, vertical: dW * 0.04),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(width: 1, color: Colors.grey.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                  offset: Offset(0, 6),
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 8)
            ]),
        child: Column(children: [
          Stack(
            children: [
              Container(
                width: dW * 0.8,
                height: 5,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
              Container(
                width: dW * 0.8 * getTimeMultiplier(),
                height: 5,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  borderRadius: BorderRadius.circular(50),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: dW * 0.035),
            child: Row(
              children: [
                SvgPicture.asset('assets/svgIcons/clock_icon_thin.svg',
                    color: Colors.black.withOpacity(0.7), height: dW * 0.05),
                Text("  ${getTimeLeftForCancellation()} left",
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                          fontSize: tS * 12,
                        )),
                Spacer(),
                GestureDetector(
                  onTap: () => showCustomDialogBox(),
                  child: Container(
                    color: Colors.transparent,
                    padding: EdgeInsets.all(3),
                    child: Text("Cancel Service",
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.red,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * headline16,
                            )),
                  ),
                )
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(right: 8.0),
                child: SvgPicture.asset('assets/svgIcons/info_icon.svg',
                    height: dW * 0.05),
              ),
              Expanded(
                child: Container(
                  child: Column(
                    children: [
                      Text(
                          "If you cancel service within 24 hrs cancellation fee will be applied and after 24 hrs you cannont cancel service",
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.grey.withOpacity(0.7),
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * headline12,
                                  )),
                    ],
                  ),
                ),
              )
            ],
          )
        ]),
      ),
    );
  }

  feedBackTextField(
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
          fontSize: tS * headline12,
          letterSpacing: .30,
          fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintStyle: Theme.of(context).textTheme.headline5!.copyWith(
            fontSize: tS * headline12,
            color: Colors.black.withOpacity(0.4),
            fontWeight: FontWeight.w500),
        contentPadding: EdgeInsets.symmetric(
          horizontal: dW * 0.034,
          vertical: dW * 0.04,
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
      keyboardType: textInputType != null ? textInputType : TextInputType.text,
      maxLines: 5,
      onChanged: (value) {},
      validator: validator,
    );
  }

  customTile(
      {required String svgIcon,
      required Widget content,
      required Function onTap,
      String? trailingText,
      String? trailingIcon}) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        width: dW,
        constraints: BoxConstraints(minHeight: dW * 0.16),
        padding:
            EdgeInsets.symmetric(horizontal: dW * 0.04, vertical: dW * 0.03),
        margin: EdgeInsets.only(bottom: dW * 0.04),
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
        child: Row(children: [
          SvgPicture.asset(svgIcon,
              color: Theme.of(context).primaryColor, height: dW * 0.06),
          Padding(padding: EdgeInsets.only(left: 8), child: content),
          Spacer(),
          if (trailingText != null)
            Container(
              alignment: Alignment.centerRight,
              constraints: BoxConstraints(maxWidth: dW * 0.3),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(trailingText,
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black.withOpacity(0.6),
                          fontWeight: FontWeight.w400,
                          fontSize: tS * 13,
                        )),
              ),
            ),
          if (trailingIcon != null)
            SvgPicture.asset(trailingIcon,
                color: Colors.black, height: dW * 0.07),
        ]),
      ),
    );
  }

  Color get serviceStatusColor {
    if (serviceRequest.serviceStatus == 'Completed') {
      return Colors.green;
    } else if (serviceRequest.serviceStatus == 'Pending') {
      return Colors.yellow.shade700;
    } else if (serviceRequest.serviceStatus == 'Stuck') {
      return Colors.orange.shade700;
    } else {
      return Colors.red;
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    serviceRequest = widget.args.serviceRequest;
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0.2,
          title: Text('Service Status',
              style: Theme.of(context).textTheme.headline2!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: tS * 17,
                  )),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
          physics: BouncingScrollPhysics(),
          child: Column(
            children: [
              SizedBox(height: dW * 0.06),
              if (widget.args.serviceRequest.isUrgent) ...[
                Container(
                    width: dW,
                    alignment: Alignment.center,
                    padding: EdgeInsets.symmetric(
                        horizontal: dW * 0.03, vertical: dW * 0.02),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: greenPrimary.withOpacity(0.1)),
                    child: Text('Express Service',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: greenPrimary,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * headline16,
                            ))),
                SizedBox(height: dW * 0.06)
              ],
              Row(
                children: [
                  Text('${serviceRequest.service.name} Service',
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Colors.black.withOpacity(0.9),
                            fontWeight: FontWeight.w600,
                            fontSize: tS * headline16,
                          )),
                  Spacer(),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, color: serviceStatusColor),
                  ),
                  Padding(
                    padding: EdgeInsets.only(left: dW * 0.02),
                    child: Text(serviceRequest.serviceStatus,
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: serviceStatusColor,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * headline12,
                            )),
                  )
                ],
              ),
              Padding(
                padding: EdgeInsets.only(top: dW * 0.02, bottom: dW * 0.03),
                child: Row(
                  children: [
                    Text(
                        'Service ID : ${serviceRequest.service.id.substring(serviceRequest.service.id.length - 10)}',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black.withOpacity(0.6),
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 13,
                            )),
                  ],
                ),
              ),
              Row(
                children: [
                  SvgPicture.asset('assets/svgIcons/calendar_icon.svg',
                      color: Theme.of(context).primaryColor, height: dW * 0.05),
                  Text(
                      '  Start date - ${DateFormat.jm().format(serviceRequest.createdAt)}, ${DateFormat('dd MMM yyyy').format(serviceRequest.createdAt)}',
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Colors.black.withOpacity(0.6),
                            fontWeight: FontWeight.w400,
                            fontSize: tS * 13,
                          )),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.03),
                child: Row(
                  children: [
                    SvgPicture.asset('assets/svgIcons/clock_icon_thin.svg',
                        color: Theme.of(context).primaryColor,
                        height: dW * 0.045),
                    Text(
                        '  Due date - ${DateFormat('dd MMM yyyy').format(serviceRequest.createdAt)}',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black.withOpacity(0.6),
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 13,
                            )),
                  ],
                ),
              ),
              if (DateTime.now().isBefore(
                      serviceRequest.createdAt.add(Duration(hours: 24))) &&
                  (serviceRequest.serviceStatus == 'Pending' ||
                      serviceRequest.serviceStatus == 'Inprogress'))
                cancelServiceContainer(),

              Divider(thickness: 1, color: Colors.grey.withOpacity(0.7)),
              Padding(
                padding: EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.03),
                child: Row(
                  children: [
                    Text('Payment Details',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * 13,
                            )),
                  ],
                ),
              ),
              Row(
                children: [
                  Text('${serviceRequest.service.name} Service',
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontSize: tS * headline14,
                          )),
                  Spacer(),
                  RichText(
                      text: TextSpan(
                          text: '\u20b9${serviceRequest.amount} ',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w600,
                                    fontSize: tS * headline12,
                                  ),
                          children: [
                        TextSpan(
                            text: "Paid",
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.green,
                                      fontWeight: FontWeight.w600,
                                      fontSize: tS * headline12,
                                    ))
                      ]))
                ],
              ),
              // SizedBox(height: dW * 0.01),
              // Row(
              //   children: [
              //     Text('razorpay@icici',
              //         style: Theme.of(context).textTheme.headline2!.copyWith(
              //               color: Colors.black.withOpacity(0.8),
              //               fontWeight: FontWeight.w400,
              //               fontSize: tS * 13,
              //             )),
              //     Spacer(),
              //     Text('ICICI00000625',
              //         style: Theme.of(context).textTheme.headline2!.copyWith(
              //               color: Colors.black.withOpacity(0.8),
              //               fontWeight: FontWeight.w400,
              //               fontSize: tS * 13,
              //             )),
              //   ],
              // ),
              if (serviceRequest.serviceStatus == 'Cancelled')
                Padding(
                  padding: EdgeInsets.only(top: dW * 0.04),
                  child: Text(
                      'Refund will be transferred to your account within 4-5 working days',
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Colors.red,
                            fontWeight: FontWeight.w400,
                            fontSize: tS * headline14,
                          )),
                ),
              Padding(
                padding: EdgeInsets.only(top: dW * 0.1, bottom: dW * 0.03),
                child: Container(
                  width: dW,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Document Details',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * 13,
                                  )),
                      SizedBox(height: dW * 0.02),
                      Text(serviceRequest.query,
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black.withOpacity(0.7),
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 13,
                                  )),
                    ],
                  ),
                ),
              ),
              if (serviceRequest.serviceStatus == "Completed")
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Theme.of(context)
                                .primaryColor
                                .withOpacity(0.1)),
                        padding: EdgeInsets.symmetric(
                            horizontal: dW * 0.02, vertical: dW * 0.02),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Find Reasponse',
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline14,
                                    )),
                            Padding(
                              padding: EdgeInsets.only(top: dW * 0.03),
                              child: Text(
                                  'Your application is submitted successfully. You can download the attached file from below',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Theme.of(context).primaryColor,
                                        fontWeight: FontWeight.w500,
                                        fontSize: tS * headline12,
                                      )),
                            ),
                            Container(
                              width: dW,
                              constraints: BoxConstraints(minHeight: dW * 0.1),
                              padding: EdgeInsets.symmetric(
                                  horizontal: dW * 0.04, vertical: dW * 0.03),
                              margin: EdgeInsets.only(
                                  bottom: dW * 0.02, top: dW * 0.03),
                              decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                      width: 1,
                                      color: Colors.grey.withOpacity(0.12)),
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                        offset: Offset(0, 6),
                                        color: Colors.grey.withOpacity(0.25),
                                        spreadRadius: 1,
                                        blurRadius: 3)
                                  ]),
                              child: Row(children: [
                                SvgPicture.asset(
                                    'assets/svgIcons/document_icon_thin.svg',
                                    color: Theme.of(context).primaryColor,
                                    height: dW * 0.06),
                                Padding(
                                    padding: EdgeInsets.only(left: 8),
                                    child: Text(
                                        'Document x ${serviceRequest.documents!.length}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headline2!
                                            .copyWith(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w400,
                                              fontSize: tS * headline14,
                                            ))),
                                Spacer(),
                                GestureDetector(
                                  onTap: () {},
                                  child: Container(
                                    padding: EdgeInsets.all(2),
                                    color: Colors.transparent,
                                    child: SvgPicture.asset(
                                        'assets/svgIcons/download_icon.svg',
                                        color: Theme.of(context).primaryColor,
                                        height: dW * 0.06),
                                  ),
                                ),
                              ]),
                            ),
                          ],
                        )),
                    Padding(
                      padding:
                          EdgeInsets.only(top: dW * 0.1, bottom: dW * 0.04),
                      child: Text("Give feedback",
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * headline16,
                                  )),
                    ),
                    Text("Rate your experience",
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * headline14,
                            )),
                    Padding(
                      padding:
                          EdgeInsets.only(top: dW * 0.05, bottom: dW * 0.02),
                      child: Text(
                          "Give your feedback, your feedback is valuable for us",
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * headline12,
                                  )),
                    ),
                    feedBackTextField(
                        controller: feedBackController,
                        hintText: 'Write your feedback here...',
                        validator: null),
                    Padding(
                      padding:
                          EdgeInsets.only(top: dW * 0.04, bottom: dW * 0.03),
                      child: buildRaisedButton(
                        dW,
                        dW * 0.12,
                        () {},
                        isSubmittingFeedback
                            ? circularForButton(dW * 0.05)
                            : Text(
                                'Submit Feedback',
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2
                                    ?.copyWith(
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
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: dW * 0.02),
                      child: Divider(
                          thickness: 1, color: Colors.grey.withOpacity(0.5)),
                    )
                  ],
                ),

              SizedBox(height: dW * 0.02),
              if (serviceRequest.documents != null &&
                  serviceRequest.documents!.isNotEmpty)
                customTile(
                    onTap: () => push(context, NamedRoute.viewDocumentsScreen,
                        arguments: ViewDocumentsScreenArguments(
                            documents: serviceRequest.documents!,
                            type: 'document')),
                    svgIcon: 'assets/svgIcons/document_icon_thin.svg',
                    content: Container(
                      constraints: BoxConstraints(maxWidth: dW * 0.35),
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                            'Document x ${serviceRequest.documents!.length}',
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * headline14,
                                    )),
                      ),
                    ),
                    trailingText: 'View documents ',
                    trailingIcon: 'assets/svgIcons/arrow_right.svg'),
              if (serviceRequest.audioNotes != null &&
                  serviceRequest.audioNotes!.isNotEmpty)
                customTile(
                    onTap: () => push(context, NamedRoute.viewDocumentsScreen,
                        arguments: ViewDocumentsScreenArguments(
                            documents: serviceRequest.audioNotes!,
                            type: 'audio')),
                    svgIcon: 'assets/svgIcons/audio_note_icon.svg',
                    content: Container(
                      constraints: BoxConstraints(maxWidth: dW * 0.35),
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                            'Audio Note x ${serviceRequest.audioNotes!.length}',
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * headline14,
                                    )),
                      ),
                    ),
                    trailingText: 'View audio notes ',
                    trailingIcon: 'assets/svgIcons/arrow_right.svg'),
              customTile(
                  onTap: () {},
                  svgIcon: 'assets/svgIcons/invoice_icon.svg',
                  content: Container(
                    constraints: BoxConstraints(maxWidth: dW * 0.35),
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Invoice',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * headline14,
                                  )),
                    ),
                  ),
                  trailingText: 'View invoice ',
                  trailingIcon: 'assets/svgIcons/arrow_right.svg'),
              customTile(
                  onTap: () => push(context, NamedRoute.chatScreen,
                      arguments: serviceRequest),
                  svgIcon: 'assets/svgIcons/chat_support_icon.svg',
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Chat Support',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: tS * headline16,
                                  )),
                      Text('Help regarding this purchase',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black.withOpacity(0.5),
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * headline12,
                                  )),
                    ],
                  ),
                  trailingIcon: 'assets/svgIcons/arrow_right.svg'),
              SizedBox(height: dW * 0.1)
            ],
          ),
        ));
  }
}
