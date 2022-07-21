import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';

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
                          shape: BoxShape.circle,
                          color: Colors.yellow.shade700),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: dW * 0.02),
                      child: Text(widget.args.serviceRequest.serviceStatus,
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.yellow.shade700,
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
                    onTap: () {},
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
