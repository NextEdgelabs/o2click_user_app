// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/commonWidgets/bottom_aligned_widget.dart';
import 'package:o2click/commonWidgets/dialog_Box.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../colors.dart';
import '../../commonWidgets/asset_svg_icon.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../commonWidgets/raised_button.dart';
import '../../fontSizes.dart';
import '../../navigation/navigators.dart';
import '../models/work_order_model.dart';
import '../providers/work_order_provider.dart';

class WorkOrderDetailsScreen extends StatefulWidget {
  WorkOrderDetailsScreen({required this.args});
  final WorkOrderDetailsScreenArguments args;

  @override
  State<WorkOrderDetailsScreen> createState() => _WorkOrderDetailsScreenState();
}

class _WorkOrderDetailsScreenState extends State<WorkOrderDetailsScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isSubmittingFeedback = false;
  bool isCancelling = false;
  int starRating = 0;
  late WorkOrder workOrder;
  Map language = {};

  late List charges;
  late int lastHour = 24;
  late DateTime lastHourDate;
  num multiplier = 0;
  Timer? _timer;

  final feedBackController = new TextEditingController();

  getTimeLeftForCancellation() {
    final Duration difference = lastHourDate.difference(DateTime.now());
    if (difference.inSeconds < 0)
      return ('$lastHour ${lastHour > 1 ? 'hrs have' : 'hr has'}') + ' passed';
    else
      return getTimeDifferenceText(difference) + ' left';
  }

  updateWorkOrderStatus(String status) async {
    isCancelling = true;
    setState(() {});
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final serviceBody = {
      "workOrderId": workOrder.id,
      "status": status,
      "roleToUpdate": "Customer"
    };
    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .updateWorkOrderStatus(
                currentStatus: workOrder.serviceStatus,
                serviceBody: serviceBody,
                fromHomeScreen: widget.args.from == 'home',
                accessToken: user.accessToken);

    if (response['success']) {
      workOrder = response['result'];
      workOrder.serviceStatus = status;
      widget.args.from == status;
    } else {
      if (response['completed'] != null) {
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .fetchSingleWorkOrderById(
          accessToken: user.accessToken,
          orderId: workOrder.id,
        );
      }
      showSnackbar(response['message'], Colors.red);
    }
    isCancelling = false;
    setState(() {});
  }

  submitFeedback() async {
    if (starRating == 0) {
      showSnackbar(language['starRatingValidation'], Colors.red);
      return;
    }
    isSubmittingFeedback = true;
    setState(() {});
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final feedbackBody = {
      "workOrderId": workOrder.id,
      "rating": starRating,
      "feedback": feedBackController.text.trim().isEmpty
          ? ''
          : feedBackController.text.trim()
    };
    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .submitFeedback(
                feedbackBody: feedbackBody,
                fromHomeScreen: widget.args.from == 'home',
                accessToken: user.accessToken);
    if (response['success']) {
      workOrder = response['result'];
      feedBackController.clear();
      showSnackbar(response['message'], Theme.of(context).primaryColor);
    } else {
      showSnackbar(response['message'], Colors.red);
    }

    isSubmittingFeedback = false;
    setState(() {});
  }

  showCancelDialogBox() {
    Platform.isIOS
        ? showCupertinoDialog(
            barrierDismissible: true,
            context: context,
            builder: (context) => CupertinoAlertDialog(
              title: Text(language['cancelService'],
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.red,
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 16,
                      )),
              content: Text(language['cancelServiceDialogContent'],
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 15,
                      )),
              actions: <Widget>[
                CupertinoDialogAction(
                  child: Text(
                    language['no'],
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
                    language['yes'],
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * 14,
                        ),
                  ),
                  onPressed: () => () {
                    pop(context);
                    updateWorkOrderStatus('Cancelled');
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
                language['cancelService'],
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.w400,
                      fontSize: tS * 14,
                    ),
              ),
              content: Text(language['cancelServiceDialogContent'],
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
                        language['no'],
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
                        updateWorkOrderStatus('Cancelled');
                      },
                      child: Text(
                        language['yes'] + ', ' + language['cancel'],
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

  showCancellationDetails() => showDialog(
      context: context,
      builder: (ctx) => CancellationChargesBox(
            updateWorkOrderStatus: updateWorkOrderStatus,
            orderId: workOrder.id,
          ));

  String getRefundNumber(int n) {
    return (n == 0
        ? 'no'
        : n == 100
            ? 'full'
            : n.toString() + '%');
  }

  String get getRefundText {
    final Duration difference =
        DateTime.now().difference(widget.args.workOrder.createdAt);
    String text = '';

    if (difference.isNegative) {
      text = 'You will get no refund if you cancel now';
//
    } else {
      for (int i = 0; i < charges.length; i++) {
        var charge;
        int j = charges.indexWhere((c) => c['position'] == (i + 1));
        if (j != -1) {
          charge = charges[j];
        }

        if (text == '' &&
            (charge['startHour'] <= difference.inHours &&
                charge['endHour'] > difference.inHours)) {
          text =
              'You will get ${getRefundNumber(charge['refundPercent'])} refund if you cancel now';
        }
      }
    }
    return text == '' ? '' : '*' + text;
  }

  cancelServiceContainer() {
    return Container(
      margin: EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.04),
      padding: EdgeInsets.only(
        left: dW * 0.05,
        right: dW * 0.05,
        top: dW * 0.055,
        bottom: dW * 0.035,
      ),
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
      child: Column(
          //
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                  width: dW * 0.8 * multiplier,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(50),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(top: dW * 0.04),
              child: Row(
                children: [
                  // if (DateTime.now().isBefore(workOrder.createdAt.add(Duration(
                  //     hours: widget.args.workOrder.isUrgent ? 1 : 24))))
                  ...[
                    SvgPicture.asset('assets/svgIcons/clock_icon_thin.svg',
                        color: Colors.black.withOpacity(0.7),
                        height: dW * 0.05),
                    Text("  " + getTimeLeftForCancellation(),
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 12,
                            )),
                  ],
                  Spacer(),
                  GestureDetector(
                    onTap: () => showCancelDialogBox(),
                    child: Container(
                      color: Color.fromRGBO(0, 0, 0, 0),
                      padding: EdgeInsets.all(3),
                      child: Text(language['cancelService'],
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * headline16,
                                  )),
                    ),
                  ),
                  GestureDetector(
                    onTap: showCancellationDetails,
                    child: Padding(
                      padding: EdgeInsets.only(top: 2.0, left: 3),
                      child: SvgPicture.asset('assets/svgIcons/info_icon.svg',
                          height: dW * 0.05),
                    ),
                  ),
                ],
              ),
            ),
            if (getRefundText != '')
              Container(
                margin: EdgeInsets.only(top: dW * 0.02),
                child: Text(getRefundText,
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.grey.withOpacity(0.7),
                          fontWeight: FontWeight.w400,
                          fontSize: tS * 12.5,
                        )),
              ),
          ]),
    );
  }

  finalResponseTile({required String type, required int count}) {
    return Container(
      width: dW,
      constraints: BoxConstraints(minHeight: dW * 0.1),
      padding: EdgeInsets.symmetric(horizontal: dW * 0.02, vertical: dW * 0.02),
      margin: EdgeInsets.only(bottom: dW * 0.02, top: dW * 0.015),
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(width: 1, color: Colors.grey.withOpacity(0.12)),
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
            type == 'document'
                ? 'assets/svgIcons/document_icon_thin.svg'
                : 'assets/svgIcons/audio_note_icon.svg',
            color: greenPrimary,
            height: dW * 0.06),
        Padding(
            padding: EdgeInsets.only(left: 8),
            child: Text(
                '${type == 'document' ? language['documents'] : language['audioNotes']} x ${count}',
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                      fontSize: tS * headline14,
                    ))),
        Spacer(),
        GestureDetector(
          onTap: () => push(context, NamedRoute.viewDocumentsScreen,
              arguments: ViewDocumentsScreenArguments(
                  documents: type == 'document'
                      ? widget.args.workOrder.finalResponse!.documents!
                      : widget.args.workOrder.finalResponse!.audioNotes!,
                  type: type)),
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: dW * 0.04, vertical: dW * 0.02),
            decoration: BoxDecoration(
                color: greenPrimary, borderRadius: BorderRadius.circular(10)),
            child: Text(language['view'],
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: tS * headline12,
                    )),
          ),
        ),
      ]),
    );
  }

  finalResponseContainer() {
    return Container(
        margin: EdgeInsets.only(bottom: dW * 0.03),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(7),
          border: Border.all(width: .7, color: greenPrimary),
          color: greenPrimary.withOpacity(.2),
        ),
        padding:
            EdgeInsets.symmetric(horizontal: dW * 0.03, vertical: dW * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(language['finalResponse'],
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: greenPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: tS * 15,
                    )),
            if (workOrder.finalResponse!.text != null &&
                workOrder.finalResponse!.text != '')
              Padding(
                padding: EdgeInsets.only(top: dW * 0.03),
                child: Text(
                    // 'Your application is submitted successfully. ${workOrder.finalResponse!.documents == null && workOrder.finalResponse!.audioNotes == null ? 'You can view the attached message from below' : 'You can download the attached file from below'}',
                    workOrder.finalResponse!.text!,
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * 14,
                        )),
              ),
            if (workOrder.finalResponse!.documents != null &&
                workOrder.finalResponse!.documents!.isNotEmpty)
              finalResponseTile(
                  type: 'document',
                  count: workOrder.finalResponse!.documents!.length),
            if (workOrder.finalResponse!.audioNotes != null &&
                workOrder.finalResponse!.audioNotes!.isNotEmpty)
              finalResponseTile(
                  type: 'audio',
                  count: workOrder.finalResponse!.audioNotes!.length),
            // if (workOrder.finalResponse!.text != null &&
            //     workOrder.finalResponse!.text != '')
            //   Padding(
            //     padding: EdgeInsets.only(
            //         left: dW * 0.01, right: dW * 0.01, top: dW * 0.02),
            //     child: Text(workOrder.finalResponse!.text!,
            //         style: Theme.of(context).textTheme.headline2!.copyWith(
            //               color: Colors.black,
            //               fontWeight: FontWeight.w500,
            //               fontSize: tS * headline14,
            //             )),
            //   ),
          ],
        ));
  }

  feedbackContainer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: dW * 0.01, bottom: dW * 0.04),
          child: Divider(thickness: 1, color: Colors.grey.withOpacity(0.5)),
        ),
        Padding(
          padding: EdgeInsets.only(top: dW * 0.01, bottom: dW * 0.04),
          child: Text(language['giveFeedback'],
              style: Theme.of(context).textTheme.headline2!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                    fontSize: tS * headline16,
                  )),
        ),
        Text(language['rateExperience'],
            style: Theme.of(context).textTheme.headline2!.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                  fontSize: tS * headline14,
                )),
        Padding(
          padding: EdgeInsets.only(top: dW * 0.02),
          child: Row(
            children: [
              customRatingStar(value: 1),
              customRatingStar(value: 2),
              customRatingStar(value: 3),
              customRatingStar(value: 4),
              customRatingStar(value: 5),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.only(top: dW * 0.06, bottom: dW * 0.02),
          child: Text(language['yourFeedbackIsValuable'],
              style: Theme.of(context).textTheme.headline2!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: tS * headline12,
                  )),
        ),
        feedBackTextField(
            controller: feedBackController,
            textCapitalization: TextCapitalization.sentences,
            hintText: language['writeFeedback'],
            validator: null),
        Padding(
          padding: EdgeInsets.only(top: dW * 0.04, bottom: dW * 0.03),
          child: buildRaisedButton(
            dW,
            dW * 0.12,
            isSubmittingFeedback ? () {} : () => submitFeedback(),
            isSubmittingFeedback
                ? circularForButton(dW * 0.05)
                : Text(
                    language['submitFeedback'],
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
        Padding(
          padding: EdgeInsets.symmetric(vertical: dW * 0.02),
          child: Divider(thickness: 1, color: Colors.grey.withOpacity(0.5)),
        )
      ],
    );
  }

  customRatingStar({required int value}) {
    return Padding(
      padding: EdgeInsets.only(right: dW * 0.03),
      child: GestureDetector(
        onTap: () {
          setState(() {
            starRating = value;
          });
        },
        child: value <= starRating
            ? SvgPicture.asset('assets/svgIcons/star_selected_icon.svg',
                height: dW * 0.07)
            : SvgPicture.asset('assets/svgIcons/star_unselected_icon.svg',
                height: dW * 0.07),
      ),
    );
  }

  refundContainer() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (workOrder.transactionStatus != 'Refund Completed' &&
            workOrder.transactionStatus != 'Refund Processing')
          Padding(
            padding: EdgeInsets.only(top: dW * 0.04),
            child: Text(
                workOrder.refundData == null
                    ? language['noRefundApplicable']
                    : language['refundWillBeProcessed'],
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.w400,
                      fontSize: tS * headline14,
                    )),
          ),
        if (workOrder.cancelledOn != null && workOrder.refundData != null) ...[
          SizedBox(height: dW * 0.03),
          Row(
            children: [
              Stack(
                alignment: AlignmentDirectional.center,
                children: [
                  // vertical line
                  Container(
                      height: dW * 0.18,
                      width: 2,
                      color: workOrder.refundedOn != null
                          ? greenPrimary
                          : Colors.grey.shade300),
                  // vertical line
                  Column(
                    children: [
                      Container(
                        width: dW * 0.05,
                        height: dW * 0.05,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle, color: greenPrimary),
                      ),
                      SizedBox(height: dW * 0.17),
                      Container(
                        width: dW * 0.05,
                        height: dW * 0.05,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: workOrder.refundedOn != null
                                ? greenPrimary
                                : Colors.grey.shade300),
                      )
                    ],
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(left: dW * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: dW * 0.04),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(language['refundProcessing'],
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: greyTextColor,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * 12,
                                    )),
                        Text(
                            DateFormat('dd MMM yyyy')
                                .format(workOrder.cancelledOn!),
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: greyTextColor2,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * 12,
                                    ))
                      ],
                    ),
                    SizedBox(height: dW * 0.135),
                    // widget.args.workOrder.refundedOn != null
                    //     ?
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(language['refundCompleted'],
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * headline12,
                                    )),
                        Text(
                            workOrder.refundedOn == null
                                ? ''
                                : DateFormat('dd MMM, yyyy')
                                    .format(workOrder.refundedOn!),
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: greyTextColor2,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * 11,
                                    ))
                      ],
                    )
                    // : Column(
                    //     crossAxisAlignment: CrossAxisAlignment.start,
                    //     children: [
                    //       Text("",
                    //           style: Theme.of(context)
                    //               .textTheme
                    //               .headline2!
                    //               .copyWith(
                    //                 color: Colors.black,
                    //                 fontWeight: FontWeight.w400,
                    //                 fontSize: tS * headline12,
                    //               )),
                    //       Text("",
                    //           style: Theme.of(context)
                    //               .textTheme
                    //               .headline2!
                    //               .copyWith(
                    //                 color: Colors.grey.withOpacity(0.8),
                    //                 fontWeight: FontWeight.w400,
                    //                 fontSize: tS * 11,
                    //               ))
                    //     ],
                    //   )
                  ],
                ),
              )
            ],
          )
        ]
      ],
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
              margin: EdgeInsets.only(right: dW * 0.01),
              alignment: Alignment.centerRight,
              constraints: BoxConstraints(maxWidth: dW * 0.3),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(trailingText,
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black.withOpacity(0.6),
                          fontWeight: FontWeight.w400,
                          fontSize: tS * 12,
                        )),
              ),
            ),
          if (trailingIcon != null)
            SvgPicture.asset(trailingIcon, color: Colors.black, height: 18),
        ]),
      ),
    );
  }

  Color get serviceStatusColor {
    if (workOrder.serviceStatus == 'Completed') {
      return Colors.green;
    } else if (workOrder.serviceStatus == 'Pending') {
      return Colors.yellow.shade700;
    } else if (workOrder.serviceStatus == 'Stuck') {
      return Colors.orange.shade700;
    } else {
      return redColor;
    }
  }

  bool get checkToShowRefundValue =>
      workOrder.refundData != null &&
      workOrder.refundData!['refundPercent'] > 0 &&
      (workOrder.transactionStatus == 'Refund Completed' ||
          workOrder.transactionStatus == 'Refund Processing');

  divider() => Divider(thickness: 1, color: Color(0xFFD9D9D9));

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  convertToExpressContainer() => Container(
        width: dW,
        decoration: BoxDecoration(
            border: Border.all(color: greenPrimary),
            borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.symmetric(vertical: dW * 0.03),
        padding:
            EdgeInsets.fromLTRB(dW * 0.04, dW * 0.04, dW * 0.04, dW * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              language['expressService'],
              style: Theme.of(context).textTheme.headline1!.copyWith(
                    fontSize: tS * 16,
                    fontWeight: FontWeight.w600,
                    color: greenSecondary,
                  ),
            ),
            SizedBox(height: dW * 0.01),
            Text(
              '*' +
                  language['convertToServiceDescription'] +
                  ' \u20B9' +
                  (widget.args.workOrder.price['express'] -
                          widget.args.workOrder.price['normal'])
                      .toString() +
                  ' ' +
                  (language['more'] as String).toLowerCase() +
                  '.*',
              style: Theme.of(context).textTheme.headline1!.copyWith(
                    fontSize: tS * 13,
                    fontWeight: FontWeight.w400,
                    color: greenPrimary,
                    fontStyle: FontStyle.italic,
                  ),
            ),
            SizedBox(height: dW * 0.045),
            Container(
              width: dW,
              child: TextButton(
                onPressed: () => push(
                    context, NamedRoute.convertToExpressScreen,
                    arguments:
                        ConvertToExpressScreenArguments(workOrder: workOrder)),
                style: TextButton.styleFrom(
                    backgroundColor: greenPrimary,
                    padding: EdgeInsets.symmetric(vertical: dW * 0.025),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10))),
                child: Text(language['convertToExpress'],
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: tS * 18,
                        )),
              ),
            )
          ],
        ),
      );

  setWorkOrder([bool listen = true]) {
    int i = -1;
    List<WorkOrder> orders = [];

    if (widget.args.from == 'Home') {
      orders = Provider.of<WorkOrderProvider>(context, listen: listen)
          .homeScreenOrders;
    } else if (widget.args.from == 'Pending') {
      orders = Provider.of<WorkOrderProvider>(context, listen: listen)
          .pendingWorkOrders;
    } else if (widget.args.from == 'Completed') {
      orders = Provider.of<WorkOrderProvider>(context, listen: listen)
          .completedWorkOrders;
    } else if (widget.args.from == 'Cancelled') {
      orders = Provider.of<WorkOrderProvider>(context, listen: listen)
          .cancelledWorkOrders;
    }

    i = orders.indexWhere((element) => element.id == workOrder.id);

    if (i != -1) {
      workOrder = orders[i];
    }
  }

  @override
  void initState() {
    super.initState();
    workOrder = widget.args.workOrder;

    setWorkOrder(false);
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    setWorkOrder();

    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          elevation: 0.5,
          title: Text(language['serviceStatus'],
              style: Theme.of(context).textTheme.headline2!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w600,
                    fontSize: tS * 17,
                  )),
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
        ),
        body: Container(
          height: dH,
          width: dW,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      SizedBox(height: dW * 0.06),
                      if (workOrder.isUrgent) ...[
                        Container(
                            width: dW,
                            alignment: Alignment.center,
                            padding: EdgeInsets.symmetric(
                                horizontal: dW * 0.03, vertical: dW * 0.02),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: greenPrimary.withOpacity(0.1)),
                            child: Text(language['expressService'],
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: greenPrimary,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline16,
                                    ))),
                        SizedBox(height: dW * 0.06)
                      ],
                      Row(
                        children: [
                          Text(
                              '${workOrder.service.name} ' +
                                  language['service'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Colors.black.withOpacity(0.9),
                                    fontWeight: FontWeight.w600,
                                    fontSize: tS * headline16,
                                  )),
                          Spacer(),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: serviceStatusColor),
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: dW * 0.02),
                            child: Text(workOrder.serviceStatus,
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: serviceStatusColor,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * headline12,
                                    )),
                          )
                        ],
                      ),
                      Padding(
                        padding:
                            EdgeInsets.only(top: dW * 0.02, bottom: dW * 0.03),
                        child: Row(
                          children: [
                            Text(
                                '${language['serviceId']} : ${workOrder.service.id.substring(workOrder.service.id.length - 10)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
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
                              color: Theme.of(context).primaryColor,
                              height: dW * 0.05),
                          Text(
                              '  ${language['requestedDate']} - ${DateFormat.jm().format(workOrder.createdAt)}, ${DateFormat('dd MMM yyyy').format(workOrder.createdAt)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Colors.black.withOpacity(0.6),
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 13,
                                  )),
                        ],
                      ),
                      Padding(
                        padding:
                            EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.03),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                                'assets/svgIcons/clock_icon_thin.svg',
                                color: Theme.of(context).primaryColor,
                                height: dW * 0.045),
                            Text(
                                '  ${language['dueDate']} - ${DateFormat('dd MMM yyyy').format(workOrder.dueDate)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.black.withOpacity(0.6),
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * 13,
                                    )),
                          ],
                        ),
                      ),
                      // if (workOrder.serviceStatus == 'Pending' ||
                      //     workOrder.serviceStatus == 'Inprogress' ||
                      //     workOrder.serviceStatus == 'Stuck')
                      //   cancelServiceContainer(),

                      // Convert to EXPRESS
                      if (!workOrder.isUrgent &&
                          workOrder.serviceStatus != 'Completed' &&
                          workOrder.serviceStatus != 'Cancelled')
                        convertToExpressContainer(),
                      //
                      divider(),
                      Padding(
                        padding:
                            EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.03),
                        child: Row(
                          children: [
                            Text(language['paymentDetails'],
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * 13,
                                    )),
                          ],
                        ),
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            alignment: Alignment.centerLeft,
                            // color: Colors.red,
                            width: dW * 0.55,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('${workOrder.service.name} Service',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                        fontSize: tS * headline14,
                                      )),
                            ),
                          ),
                          Spacer(),
                          Container(
                            // color: Colors.red,
                            alignment: Alignment.centerRight,
                            width: dW * 0.35,
                            child: RichText(
                                textAlign: TextAlign.right,
                                text: TextSpan(
                                    text: checkToShowRefundValue
                                        ? '\u20b9 ${convertAmountString(getRefundValue(workOrder.refundData!))}'
                                        : '\u20b9 ${convertAmountString(workOrder.totalAmount.toDouble())}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline2!
                                        .copyWith(
                                          color: Colors.black,
                                          fontWeight: FontWeight.w600,
                                          fontSize: tS * 13,
                                        ),
                                    children: [
                                      if (checkToShowRefundValue)
                                        TextSpan(
                                            text:
                                                ' (${workOrder.refundData!['refundPercent']}%)',
                                            style: Theme.of(context)
                                                .textTheme
                                                .headline2!
                                                .copyWith(
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: tS * 13,
                                                )),
                                      TextSpan(
                                          text: checkToShowRefundValue
                                              ? ('  ' + language['refunded'])
                                              : ('  ' + language['paid']),
                                          style: Theme.of(context)
                                              .textTheme
                                              .headline2!
                                              .copyWith(
                                                color: creditColor,
                                                fontWeight: FontWeight.w600,
                                                fontSize: tS * 13,
                                              ))
                                    ])),
                          )
                        ],
                      ),

                      // Convert to Express
                      if (workOrder.convertToExpressTransactionStatus != null &&
                          !checkToShowRefundValue)
                        Padding(
                          padding: EdgeInsets.only(top: dW * 0.03),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                alignment: Alignment.centerLeft,
                                // color: Colors.red,
                                width: dW * 0.55,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Convert to Express',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline2!
                                          .copyWith(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500,
                                            fontSize: tS * headline14,
                                          )),
                                ),
                              ),
                              Spacer(),
                              Container(
                                // color: Colors.red,
                                alignment: Alignment.centerRight,
                                width: dW * 0.35,
                                child: RichText(
                                    textAlign: TextAlign.right,
                                    text: TextSpan(
                                        text:
                                            '\u20b9 ${convertAmountString(workOrder.conversionTotalAmount!.toDouble())}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headline2!
                                            .copyWith(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w600,
                                              fontSize: tS * 13,
                                            ),
                                        children: [
                                          TextSpan(
                                              text: workOrder
                                                          .convertToExpressTransactionStatus ==
                                                      'Success'
                                                  ? ('  ' + language['paid'])
                                                  : workOrder
                                                      .convertToExpressTransactionStatus,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headline2!
                                                  .copyWith(
                                                    color: creditColor,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: tS * 13,
                                                  ))
                                        ])),
                              )
                            ],
                          ),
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
                      if (workOrder.serviceStatus == 'Cancelled')
                        refundContainer(),
                      Padding(
                        padding:
                            EdgeInsets.only(top: dW * 0.1, bottom: dW * 0.03),
                        child: Container(
                          width: dW,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(language['queryDetails'],
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                        fontSize: tS * 13,
                                      )),
                              SizedBox(height: dW * 0.02),
                              Text(workOrder.query,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black.withOpacity(0.7),
                                        fontWeight: FontWeight.w400,
                                        fontSize: tS * 13,
                                      )),
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding:
                            EdgeInsets.only(top: dW * 0.02, bottom: dW * 0.03),
                        child: Container(
                          width: dW,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(language['instructions'],
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                        fontSize: tS * 13,
                                      )),
                              SizedBox(height: dW * 0.01),
                              Text(workOrder.instructions,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black.withOpacity(0.7),
                                        fontWeight: FontWeight.w400,
                                        fontSize: tS * 13,
                                      )),
                            ],
                          ),
                        ),
                      ),
                      if (workOrder.serviceStatus == "Completed") ...[
                        if (workOrder.finalResponse != null)
                          finalResponseContainer(),
                        if (workOrder.feedback == null) feedbackContainer(),
                      ],
                      SizedBox(height: dW * 0.02),
                      if (workOrder.documents != null &&
                          workOrder.documents!.isNotEmpty)
                        customTile(
                            onTap: () => push(
                                context, NamedRoute.viewDocumentsScreen,
                                arguments: ViewDocumentsScreenArguments(
                                    documents: workOrder.documents!,
                                    type: 'document')),
                            svgIcon: 'assets/svgIcons/document_icon_thin.svg',
                            content: Container(
                              constraints: BoxConstraints(maxWidth: dW * 0.35),
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                    language['documents'] +
                                        ' x ${workOrder.documents!.length}',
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
                            trailingText: language['viewDocuments'],
                            trailingIcon: 'assets/svgIcons/arrow_right.svg'),
                      if (workOrder.audioNotes != null &&
                          workOrder.audioNotes!.isNotEmpty)
                        customTile(
                            onTap: () => push(
                                context, NamedRoute.viewDocumentsScreen,
                                arguments: ViewDocumentsScreenArguments(
                                    documents: workOrder.audioNotes!,
                                    type: 'audio')),
                            svgIcon: 'assets/svgIcons/audio_note_icon.svg',
                            content: Container(
                              constraints: BoxConstraints(maxWidth: dW * 0.35),
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                    language['audioNotes'] +
                                        ' x ${workOrder.audioNotes!.length}',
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
                            trailingText: language['viewAudioNotes'] + ' ',
                            trailingIcon: 'assets/svgIcons/arrow_right.svg'),
                      customTile(
                          onTap: () => push(context, NamedRoute.invoiceScreen,
                              arguments: widget.args.workOrder),
                          svgIcon: 'assets/svgIcons/invoice_icon.svg',
                          content: Container(
                            constraints: BoxConstraints(maxWidth: dW * 0.35),
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(language['invoice'],
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w400,
                                        fontSize: tS * headline14,
                                      )),
                            ),
                          ),
                          trailingText: language['viewInvoice'] + ' ',
                          trailingIcon: 'assets/svgIcons/arrow_right.svg'),

                      // CANCEL SERVICE
                      if (workOrder.serviceStatus == 'Pending' ||
                          workOrder.serviceStatus == 'Inprogress' ||
                          workOrder.serviceStatus == 'Stuck')
                        Padding(
                          padding: EdgeInsets.only(top: dW * 0.07),
                          child: buildRaisedButton(
                            dW,
                            dW * 0.13,
                            showCancellationDetails,
                            isCancelling
                                ? circularForButton(dW * 0.05)
                                : Text(
                                    language['cancelService'],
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
                      SizedBox(height: dW * 0.1)
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => push(context, NamedRoute.chatScreen,
                    arguments: workOrder.chatRoomId),
                child: BottomAlignedWidget(
                  dW: dW,
                  dH: dH,
                  onPressed: () {},
                  buttonText: '',
                  child: Padding(
                    padding: EdgeInsets.all(dW * 0.01),
                    child: Row(
                      children: [
                        Padding(
                          padding: EdgeInsets.only(right: dW * 0.025),
                          child: SvgPicture.asset(
                              'assets/svgIcons/chat_support_icon.svg',
                              color: Theme.of(context).primaryColor,
                              height: dW * 0.06),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(language['chatSupport'],
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: tS * headline16,
                                    )),
                            Text(language['chatSupportDescription'],
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.black.withOpacity(0.5),
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * headline12,
                                    )),
                          ],
                        ),
                        Spacer(),
                        SvgPicture.asset('assets/svgIcons/arrow_right.svg',
                            color: Colors.black, height: 22),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ));
  }
}

// ignore: must_be_immutable
class CancellationChargesBox extends StatefulWidget {
  final Function updateWorkOrderStatus;
  final String orderId;

  CancellationChargesBox({
    Key? key,
    required this.updateWorkOrderStatus,
    required this.orderId,
  }) : super(key: key);

  @override
  State<CancellationChargesBox> createState() => _CancellationChargesBoxState();
}

class _CancellationChargesBoxState extends State<CancellationChargesBox> {
  bool isLoading = false;
  bool isExpanded = false;
  double tS = 0;
  double dW = 0;
  double dH = 0;

  late Map applicableCharge;

  Map language = {};

  titleStyle(Color color) => TextStyle(
        color: color,
        fontSize: tS * 13,
        fontWeight: FontWeight.w500,
      );

  Widget chargeRow(Map charge) => Padding(
        padding: EdgeInsets.only(top: dW * 0.02),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              alignment: Alignment.centerLeft,
              width: dW * 0.5,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('${charge['position']}. ' + charge['title'] + ' -',
                    style: TextStyle(
                      fontSize: tS * 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF5E5E5E),
                    )),
              ),
            ),
            Container(
              alignment: Alignment.centerRight,
              width: dW * 0.25,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                    (charge['refundPercent'] == 100
                            ? 'Full'
                            : charge['refundPercent'] == 0
                                ? 'No'
                                : (charge['refundPercent'].toString() + '%')) +
                        ' Refund',
                    style: TextStyle(
                      fontSize: tS * 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF5E5E5E),
                    )),
              ),
            ),
          ],
        ),
      );

  Widget displayCharges(List charges) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: charges.map<Widget>((c) => chargeRow(c)).toList(),
      );

  init() async {
    setState(() => isLoading = true);
    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .getCancellationEligibility(
      accessToken:
          Provider.of<AuthProvider>(context, listen: false).user.accessToken,
      query: '?orderId=${widget.orderId}',
    );
    //
    if (response['success']) {
      applicableCharge = response['result'];
    } else {
      pop(context);
      showSnackbar(response['message'], Colors.red);
    }

    setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();

    init();
  }

  @override
  Widget build(BuildContext context) {
    tS = MediaQuery.of(context).textScaleFactor;
    dW = MediaQuery.of(context).size.width;
    dH = MediaQuery.of(context).size.height;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return AlertDialog(
      insetPadding: EdgeInsets.symmetric(horizontal: dW * 0.05),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: Text(
        language['cancelService'],
        style: Theme.of(context).textTheme.headline1!.copyWith(
              fontSize: tS * 15,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).primaryColor,
            ),
      ),
      content: Container(
        width: dW,
        child: isLoading
            ? SizedBox(
                height: dW * 0.3,
                child: Center(
                  child: CircularLoader(android: dW * 0.06, iOS: 11.0),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                      (applicableCharge['refundPercent'] == 0
                              ? language['notEligibleFor']
                              : (language['eligibleFor'] +
                                  applicableCharge['refundPercent'].toString() +
                                  language['%RefundIfCancelNow'])) +
                          ' ' +
                          language['confirmCancelService'],
                      style: TextStyle(
                        color: Color(0xff3E3E3E),
                        fontSize: tS * 14.5,
                        fontWeight: FontWeight.w500,
                      )),
                  //
                  Container(
                    padding:
                        EdgeInsets.only(bottom: dW * (isExpanded ? 0.04 : 0)),
                    decoration: BoxDecoration(
                        border: Border(
                            bottom: BorderSide(
                                width: 1, color: Color(0xFFF2F2F2)))),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          GestureDetector(
                            onTap: () =>
                                setState(() => isExpanded = !isExpanded),
                            child: Container(
                              color: Colors.transparent,
                              margin: EdgeInsets.only(
                                  top: dW * 0.055, bottom: dW * 0.03),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Cancellation Charges',
                                      style: TextStyle(
                                        color: Color(0xff5E5E5E),
                                        fontSize: tS * 12,
                                        fontWeight: FontWeight.w500,
                                        letterSpacing: .5,
                                      )),
                                  Transform.rotate(
                                      angle:
                                          isExpanded ? -math.pi : 0 / math.pi,
                                      child: const AssetSvgIcon(
                                          iconName: 'dropdown'))
                                ],
                              ),
                            ),
                          ),
                          //
                          if (isExpanded) ...[
                            Text('Normal Service',
                                style: titleStyle(Color(0xffFFB682))),
                            displayCharges(
                                Provider.of<WorkOrderProvider>(context)
                                    .normalCancellationCharges),
                            SizedBox(height: dW * 0.04),
                            Text('Express Service',
                                style: titleStyle(Color(0xff10B981))),
                            displayCharges(
                                Provider.of<WorkOrderProvider>(context)
                                    .expressCancellationCharges),
                          ]
                        ]),
                  ),
                  //
                ],
              ),
      ),
      actionsAlignment: MainAxisAlignment.center,
      actionsPadding: EdgeInsets.only(bottom: dW * 0.035),
      actions: isLoading
          ? []
          : [
              TextButton(
                style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: dW * 0.05,
                      vertical: dW * 0.027,
                    ),
                    backgroundColor: Color(0xFFFFE8D2),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5))),
                onPressed: () {
                  pop(context);
                  widget.updateWorkOrderStatus('Cancelled');
                },
                child: Text(
                  language['cancelService'],
                  style: TextStyle(
                    fontSize: tS * 14,
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: dW * 0.04),
              TextButton(
                style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(
                      horizontal: dW * 0.05,
                      vertical: dW * 0.027,
                    ),
                    backgroundColor: Theme.of(context).primaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5))),
                onPressed: () => pop(context),
                child: Text(
                  language['dontCancel'],
                  style: TextStyle(
                    fontSize: tS * 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
    );
  }
}
