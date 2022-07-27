import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';

import '../../commonWidgets/circular_loader.dart';
import '../../commonWidgets/raised_button.dart';
import '../../fontSizes.dart';
import '../../navigation/navigators.dart';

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
  final feedBackController = new TextEditingController();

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
          if (trailingIcon != null)
            SvgPicture.asset(trailingIcon,
                color: Colors.black, height: dW * 0.07),
        ]),
      ),
    );
  }

  Color get serviceStatusColor {
    if (widget.args.serviceRequest.serviceStatus == 'Completed') {
      return Colors.green;
    } else if (widget.args.serviceRequest.serviceStatus == 'Pending') {
      return Colors.yellow.shade700;
    } else if (widget.args.serviceRequest.serviceStatus == 'Stuck') {
      return Colors.orange.shade700;
    } else {
      return Colors.red;
    }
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
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              children: [
                SizedBox(height: dW * 0.06),
                Row(
                  children: [
                    Text('${widget.args.serviceRequest.service.name} Service',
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
                      child: Text(widget.args.serviceRequest.serviceStatus,
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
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
                          'Service ID : ${widget.args.serviceRequest.service.id.substring(widget.args.serviceRequest.service.id.length - 10)}',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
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
                        '  Start date - ${DateFormat.jm().format(widget.args.serviceRequest.createdAt)}, ${DateFormat('dd MMM yyyy').format(widget.args.serviceRequest.createdAt)}',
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
                          '  Due date - ${DateFormat('dd MMM yyyy').format(widget.args.serviceRequest.createdAt)}',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black.withOpacity(0.6),
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 13,
                                  )),
                    ],
                  ),
                ),
                Divider(thickness: 1, color: Colors.grey.withOpacity(0.7)),
                Padding(
                  padding: EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.03),
                  child: Row(
                    children: [
                      Text('Payment Details',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * 13,
                                  )),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Text('${widget.args.serviceRequest.service.name} Service',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * headline14,
                            )),
                    Spacer(),
                    RichText(
                        text: TextSpan(
                            text: '\u20b9${widget.args.serviceRequest.amount} ',
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w600,
                                      fontSize: tS * headline12,
                                    ),
                            children: [
                          TextSpan(
                              text: "Paid",
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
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
                        Text(widget.args.serviceRequest.query,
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
                if (widget.args.serviceRequest.serviceStatus == "Complete")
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
                                constraints:
                                    BoxConstraints(minHeight: dW * 0.1),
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
                                          'Document x ${widget.args.serviceRequest.documents!.length}',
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
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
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
                if (widget.args.serviceRequest.documents != null &&
                    widget.args.serviceRequest.documents!.isNotEmpty)
                  customTile(
                      onTap: () => push(context, NamedRoute.viewDocumentsScreen,
                          arguments: ViewDocumentsScreenArguments(
                              documents: widget.args.serviceRequest.documents!,
                              type: 'document')),
                      svgIcon: 'assets/svgIcons/document_icon_thin.svg',
                      content: Text(
                          'Document x ${widget.args.serviceRequest.documents!.length}',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * headline14,
                                  )),
                      trailingIcon: 'assets/svgIcons/arrow_right.svg'),
                if (widget.args.serviceRequest.audioNotes != null &&
                    widget.args.serviceRequest.audioNotes!.isNotEmpty)
                  customTile(
                      onTap: () => push(context, NamedRoute.viewDocumentsScreen,
                          arguments: ViewDocumentsScreenArguments(
                              documents: widget.args.serviceRequest.audioNotes!,
                              type: 'audio')),
                      svgIcon: 'assets/svgIcons/audio_note_icon.svg',
                      content: Text(
                          'Audio Note x ${widget.args.serviceRequest.audioNotes!.length}',
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * headline14,
                                  )),
                      trailingIcon: 'assets/svgIcons/arrow_right.svg'),
                customTile(
                    onTap: () {},
                    svgIcon: 'assets/svgIcons/download_icon.svg',
                    content: Text('Download Invoice',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * headline14,
                            ))),
                customTile(
                    onTap: () => push(context, NamedRoute.chatScreen,
                        arguments: widget.args.serviceRequest),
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
          ),
        ));
  }
}
