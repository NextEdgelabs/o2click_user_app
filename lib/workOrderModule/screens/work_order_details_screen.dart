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
import '../models/work_order_model.dart';
import '../providers/work_order_provider.dart';

class workOrderDetailsScreen extends StatefulWidget {
  workOrderDetailsScreen({required this.args});
  final workOrderDetailsScreenArguments args;

  @override
  State<workOrderDetailsScreen> createState() => _workOrderDetailsScreenState();
}

class _workOrderDetailsScreenState extends State<workOrderDetailsScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isSubmittingFeedback = false;
  bool isCancelling = false;
  int starRating = 0;
  late WorkOrder workOrder;
  final feedBackController = new TextEditingController();

  getTimeLeftForCancellation() {
    DateTime dateAfter24hrs = workOrder.createdAt.add(Duration(hours: 24));

    return getTimeDifferenceText(DateTime.now(), dateAfter24hrs);
  }

  getTimeMultiplier() {
    DateTime dateAfter24hrs = workOrder.createdAt.add(Duration(hours: 24));
    num diff = dateAfter24hrs.difference(DateTime.now()).inHours;
    num multiplier = (24 - diff) / 24;
    return multiplier;
  }

  updateWorkOrderStatus(String status) async {
    isCancelling = true;
    setState(() {});
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final serviceBody = {
      "workOrderId": widget.args.workOrder.id,
      "status": status,
      "roleToUpdate": "Customer"
    };
    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .updateWorkOrderStatus(
                currentStatus: workOrder.serviceStatus,
                serviceBody: serviceBody,
                fromHomeScreen: widget.args.fromHomeScreen,
                accessToken: user.accessToken);
    if (response['success']) {
      workOrder.serviceStatus = status;
    } else {
      if (response['result'] != null) {
        workOrder = response['result'];
        showCannotCancelDialogBox();
      } else
        showSnackbar(response['message'], Colors.red);
    }
    isCancelling = false;
    setState(() {});
  }

  submitFeedback() async {
    if (starRating == 0) {
      showSnackbar('Atleast 1-star rating is required', Colors.red);
      return;
    }
    isSubmittingFeedback = true;
    setState(() {});
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final feedbackBody = {
      "workOrderId": widget.args.workOrder.id,
      "rating": starRating,
      "feedback": feedBackController.text.trim().isEmpty
          ? ''
          : feedBackController.text.trim()
    };
    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .submitFeedback(
                feedbackBody: feedbackBody,
                fromHomeScreen: widget.args.fromHomeScreen,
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
                        updateWorkOrderStatus('Cancelled');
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
            color: Theme.of(context).primaryColor,
            height: dW * 0.06),
        Padding(
            padding: EdgeInsets.only(left: 8),
            child: Text(
                '${type == 'document' ? 'Document' : 'Audio Note'} x ${count}',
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
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(10)),
            child: Text('View',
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
            borderRadius: BorderRadius.circular(10),
            color: Theme.of(context).primaryColor.withOpacity(0.1)),
        padding:
            EdgeInsets.symmetric(horizontal: dW * 0.03, vertical: dW * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Final Response',
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w500,
                      fontSize: tS * headline14,
                    )),
            if (workOrder.finalResponse!.text != null &&
                workOrder.finalResponse!.text != '')
              Padding(
                padding: EdgeInsets.only(top: dW * 0.03),
                child: Text(
                    // 'Your application is submitted successfully. ${workOrder.finalResponse!.documents == null && workOrder.finalResponse!.audioNotes == null ? 'You can view the attached message from below' : 'You can download the attached file from below'}',
                    workOrder.finalResponse!.text!,
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * headline12,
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
          child: Text("Give feedback",
              style: Theme.of(context).textTheme.headline2!.copyWith(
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
          child: Text("Give your feedback, your feedback is valuable for us",
              style: Theme.of(context).textTheme.headline2!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                    fontSize: tS * headline12,
                  )),
        ),
        feedBackTextField(
            controller: feedBackController,
            textCapitalization: TextCapitalization.sentences,
            hintText: 'Write your feedback here...',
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
                    'Submit Feedback',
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
      children: [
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
        if (widget.args.workOrder.cancelledOn != null) ...[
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
                      color: widget.args.workOrder.refundedOn != null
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
                            color: widget.args.workOrder.refundedOn != null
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
                  children: [
                    SizedBox(height: dW * 0.04),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Refund Processing",
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: greyTextColor,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * 12,
                                    )),
                        Text(
                            DateFormat('dd MMM yyyy')
                                .format(widget.args.workOrder.cancelledOn!),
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
                        Text("Refund Completed",
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * headline12,
                                    )),
                        Text(
                            widget.args.workOrder.refundedOn == null
                                ? ''
                                : DateFormat('dd MMM, yyyy')
                                    .format(widget.args.workOrder.refundedOn!),
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.grey.withOpacity(0.8),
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    workOrder = widget.args.workOrder;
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
              if (widget.args.workOrder.isUrgent) ...[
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
                  Text('${workOrder.service.name} Service',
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
                    child: Text(workOrder.serviceStatus,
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
                        'Service ID : ${workOrder.service.id.substring(workOrder.service.id.length - 10)}',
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
                      '  Requested date - ${DateFormat.jm().format(workOrder.createdAt)}, ${DateFormat('dd MMM yyyy').format(workOrder.createdAt)}',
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
                        '  Due date - ${DateFormat('dd MMM yyyy').format(workOrder.createdAt)}',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black.withOpacity(0.6),
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 13,
                            )),
                  ],
                ),
              ),
              if (DateTime.now()
                      .isBefore(workOrder.createdAt.add(Duration(hours: 24))) &&
                  (workOrder.serviceStatus == 'Pending' ||
                      workOrder.serviceStatus == 'Inprogress'))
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
                  Text('${workOrder.service.name} Service',
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                            fontSize: tS * headline14,
                          )),
                  Spacer(),
                  RichText(
                      text: TextSpan(
                          text:
                              '\u20b9 ${workOrder.totalAmount.toStringAsFixed(2)} ',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w600,
                                    fontSize: tS * 13,
                                  ),
                          children: [
                        TextSpan(
                            text: " Paid",
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: creditColor,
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
              if (workOrder.serviceStatus == 'Cancelled') refundContainer(),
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
                      Text(workOrder.query,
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
              if (workOrder.serviceStatus == "Completed") ...[
                if (workOrder.finalResponse != null) finalResponseContainer(),
                if (workOrder.feedback == null) feedbackContainer(),
              ],
              SizedBox(height: dW * 0.02),
              if (workOrder.documents != null &&
                  workOrder.documents!.isNotEmpty)
                customTile(
                    onTap: () => push(context, NamedRoute.viewDocumentsScreen,
                        arguments: ViewDocumentsScreenArguments(
                            documents: workOrder.documents!, type: 'document')),
                    svgIcon: 'assets/svgIcons/document_icon_thin.svg',
                    content: Container(
                      constraints: BoxConstraints(maxWidth: dW * 0.35),
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Document x ${workOrder.documents!.length}',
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
              if (workOrder.audioNotes != null &&
                  workOrder.audioNotes!.isNotEmpty)
                customTile(
                    onTap: () => push(context, NamedRoute.viewDocumentsScreen,
                        arguments: ViewDocumentsScreenArguments(
                            documents: workOrder.audioNotes!, type: 'audio')),
                    svgIcon: 'assets/svgIcons/audio_note_icon.svg',
                    content: Container(
                      constraints: BoxConstraints(maxWidth: dW * 0.35),
                      alignment: Alignment.centerLeft,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                            'Audio Note x ${workOrder.audioNotes!.length}',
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
                  onTap: () => push(context, NamedRoute.invoiceScreen,
                      arguments: widget.args.workOrder),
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
                      arguments: workOrder.chatRoomId),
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
