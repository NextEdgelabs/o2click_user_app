import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/colors.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/workOrderModule/models/work_order_model.dart';

import '../../fontSizes.dart';

class ServiceRequestTile extends StatefulWidget {
  ServiceRequestTile({required this.args});
  final ServiceRequestTileArguments args;

  @override
  State<ServiceRequestTile> createState() => _ServiceRequestTileState();
}

class _ServiceRequestTileState extends State<ServiceRequestTile> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;

  Color get serviceStatusColor {
    if (widget.args.workOrder.serviceStatus == 'Completed') {
      return Colors.green;
    } else if (widget.args.workOrder.serviceStatus == 'Pending') {
      return Colors.yellow.shade700;
    } else if (widget.args.workOrder.serviceStatus == 'Stuck') {
      return Colors.orange.shade700;
    } else {
      return Colors.red;
    }
  }

  customRatingStar({required int value}) {
    return Padding(
      padding: EdgeInsets.only(left: dW * 0.01),
      child: value <= widget.args.workOrder.feedback!['rating']
          ? SvgPicture.asset('assets/svgIcons/star_selected_icon.svg',
              height: dW * 0.05)
          : SvgPicture.asset('assets/svgIcons/star_unselected_icon.svg',
              height: dW * 0.05),
    );
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return GestureDetector(
        onTap: () => push(context, NamedRoute.serivceRequestDetailsScreen,
            arguments: workOrderDetailsScreenArguments(
                workOrder: widget.args.workOrder,
                fromHomeScreen: widget.args.fromHomeScreen)),
        child: Container(
          width: dW,
          margin: EdgeInsets.only(top: dW * 0.04),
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
          padding: widget.args.workOrder.isUrgent
              ? null
              : EdgeInsets.symmetric(
                  vertical: dW * 0.05, horizontal: dW * 0.05),
          child: Column(
            children: [
              if (widget.args.workOrder.isUrgent)
                Container(
                  width: dW,
                  alignment: Alignment.center,
                  padding: EdgeInsets.symmetric(vertical: dW * 0.02),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(10),
                          topRight: Radius.circular(10)),
                      color: greenPrimary.withOpacity(0.15)),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text('Express Service',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: greenPrimary,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * headline14,
                            )),
                  ),
                ),
              Padding(
                padding: widget.args.workOrder.isUrgent
                    ? EdgeInsets.symmetric(
                        vertical: dW * 0.05, horizontal: dW * 0.05)
                    : EdgeInsets.zero,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text('${widget.args.workOrder.service.name} Service',
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w600,
                                      fontSize: tS * headline14,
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
                          child: Text(widget.args.workOrder.serviceStatus,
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
                    if (widget.args.workOrder.documents != null &&
                        widget.args.workOrder.documents!.isNotEmpty)
                      Padding(
                        padding:
                            EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.02),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                                'assets/svgIcons/document_icon.svg',
                                height: dW * 0.05),
                            Padding(
                              padding: EdgeInsets.only(left: dW * 0.02),
                              child: Text(
                                  "Document x ${widget.args.workOrder.documents!.length}",
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w400,
                                        fontSize: tS * headline12,
                                      )),
                            ),
                          ],
                        ),
                      ),
                    if (widget.args.workOrder.audioNotes != null &&
                        widget.args.workOrder.audioNotes!.isNotEmpty)
                      Padding(
                        padding:
                            EdgeInsets.only(top: dW * 0.015, bottom: dW * 0.02),
                        child: Row(
                          children: [
                            SvgPicture.asset(
                                'assets/svgIcons/audio_note_icon_thick.svg',
                                height: dW * 0.05),
                            Padding(
                              padding: EdgeInsets.only(left: dW * 0.02),
                              child: Text(
                                  "Audio Notes x ${widget.args.workOrder.audioNotes!.length}",
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w400,
                                        fontSize: tS * headline12,
                                      )),
                            ),
                          ],
                        ),
                      ),
                    Divider(
                      thickness: 1,
                      color: Colors.grey.withOpacity(0.5),
                      height: dW * 0.04,
                    ),
                    widget.args.workOrder.serviceStatus == 'Completed'
                        ? Row(
                            children: [
                              SvgPicture.asset(
                                  'assets/svgIcons/complete_icon.svg',
                                  height: dW * 0.05),
                              if (widget.args.workOrder.completedOn != null)
                                Padding(
                                  padding: EdgeInsets.only(left: dW * 0.02),
                                  child: Text(
                                      "${DateFormat('dd MMM yyyy').format(widget.args.workOrder.completedOn!)}",
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline2!
                                          .copyWith(
                                            color:
                                                Colors.black.withOpacity(0.8),
                                            fontWeight: FontWeight.w400,
                                            fontSize: tS * headline12,
                                          )),
                                ),
                              Spacer(),
                              Text(
                                  "\u20b9${widget.args.workOrder.amount.toStringAsFixed(2)} paid",
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.black,
                                        fontWeight: FontWeight.w500,
                                        fontSize: tS * headline12,
                                      )),
                            ],
                          )
                        : widget.args.workOrder.serviceStatus == 'Cancelled'
                            ? Row(
                                children: [
                                  SvgPicture.asset(
                                      'assets/svgIcons/cancelled_icon.svg',
                                      height: dW * 0.05),
                                  if (widget.args.workOrder.cancelledOn != null)
                                    Padding(
                                      padding: EdgeInsets.only(left: dW * 0.02),
                                      child: Text(
                                          "Cancelled on - ${DateFormat('dd MMM yyyy').format(widget.args.workOrder.cancelledOn!)}",
                                          style: Theme.of(context)
                                              .textTheme
                                              .headline2!
                                              .copyWith(
                                                color: Colors.black
                                                    .withOpacity(0.8),
                                                fontWeight: FontWeight.w400,
                                                fontSize: tS * headline12,
                                              )),
                                    ),
                                  Spacer(),
                                  Text(
                                      "\u20b9${widget.args.workOrder.amount.toStringAsFixed(2)} paid",
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline2!
                                          .copyWith(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500,
                                            fontSize: tS * headline12,
                                          )),
                                ],
                              )
                            : Row(
                                children: [
                                  SvgPicture.asset(
                                      'assets/svgIcons/clock_icon.svg',
                                      height: dW * 0.05),
                                  Padding(
                                    padding: EdgeInsets.only(left: dW * 0.02),
                                    child: Text(
                                        "Due date - ${DateFormat('dd MMM yyyy').format(widget.args.workOrder.dueDate)}",
                                        style: Theme.of(context)
                                            .textTheme
                                            .headline2!
                                            .copyWith(
                                              color:
                                                  Colors.black.withOpacity(0.8),
                                              fontWeight: FontWeight.w400,
                                              fontSize: tS * headline12,
                                            )),
                                  ),
                                  Spacer(),
                                  Text(
                                      "\u20b9${widget.args.workOrder.amount.toStringAsFixed(2)} paid",
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline2!
                                          .copyWith(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500,
                                            fontSize: tS * headline12,
                                          )),
                                ],
                              ),
                    if (widget.args.workOrder.serviceStatus == 'Completed' &&
                        widget.args.workOrder.feedback != null) ...[
                      Divider(
                        thickness: 1,
                        color: Colors.grey.withOpacity(0.5),
                        height: dW * 0.04,
                      ),
                      Padding(
                        padding: EdgeInsets.only(top: dW * 0.01),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Rate Service",
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline12,
                                    )),
                            Row(
                              children: [
                                customRatingStar(value: 1),
                                customRatingStar(value: 2),
                                customRatingStar(value: 3),
                                customRatingStar(value: 4),
                                customRatingStar(value: 5),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            ],
          ),
        ));
  }
}
