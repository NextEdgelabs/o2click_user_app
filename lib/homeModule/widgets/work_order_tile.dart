// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/colors.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/workOrderModule/models/work_order_model.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../fontSizes.dart';
import '../../workOrderModule/providers/work_order_provider.dart';

class WorkOrderTile extends StatefulWidget {
  WorkOrderTile({required this.args});
  final WorkOrderTileArguments args;

  @override
  State<WorkOrderTile> createState() => _WorkOrderTileState();
}

class _WorkOrderTileState extends State<WorkOrderTile> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;

  Map language = {};
  late WorkOrder workOrder;

  Color get serviceStatusColor {
    if (workOrder.serviceStatus == 'Completed') {
      return Colors.green;
    } else if (workOrder.serviceStatus == 'Pending') {
      return Colors.yellow.shade700;
    } else if (workOrder.serviceStatus == 'Stuck') {
      return Colors.orange.shade700;
    } else {
      return Colors.red;
    }
  }

  customRatingStar({required int value}) {
    return Padding(
      padding: EdgeInsets.only(left: dW * 0.01),
      child: value <= workOrder.feedback!['rating']
          ? SvgPicture.asset('assets/svgIcons/star_selected_icon.svg',
              height: dW * 0.05)
          : SvgPicture.asset('assets/svgIcons/star_unselected_icon.svg',
              height: dW * 0.05),
    );
  }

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

    return GestureDetector(
        onTap: () => push(context, NamedRoute.workOrderDetailsScreen,
            arguments: WorkOrderDetailsScreenArguments(
                workOrder: workOrder, from: widget.args.from)),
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
          padding: workOrder.isUrgent
              ? null
              : EdgeInsets.symmetric(
                  vertical: dW * 0.04, horizontal: dW * 0.05),
          child: Column(
            children: [
              if (workOrder.isUrgent)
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
                    child: Text(language['expressService'],
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: greenPrimary,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * headline14,
                            )),
                  ),
                ),
              Padding(
                padding: workOrder.isUrgent
                    ? EdgeInsets.symmetric(
                        vertical: dW * 0.05, horizontal: dW * 0.05)
                    : EdgeInsets.zero,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text('${workOrder.service.name} ${language['service']}',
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
                    if (workOrder.documents != null &&
                        workOrder.documents!.isNotEmpty)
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
                                  language['documents'] +
                                      " x ${workOrder.documents!.length}",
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
                    if (workOrder.audioNotes != null &&
                        workOrder.audioNotes!.isNotEmpty)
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
                                  language['audioNotes'] +
                                      " x ${workOrder.audioNotes!.length}",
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
                    workOrder.serviceStatus == 'Completed'
                        ? Row(
                            children: [
                              SvgPicture.asset(
                                  'assets/svgIcons/complete_icon.svg',
                                  height: dW * 0.05),
                              if (workOrder.completedOn != null)
                                Padding(
                                  padding: EdgeInsets.only(left: dW * 0.02),
                                  child: Text(
                                      "${DateFormat('dd MMM yyyy').format(workOrder.completedOn!)}",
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
                                  "\u20b9 ${workOrder.totalAmount.toStringAsFixed(2)} paid",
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
                        : workOrder.serviceStatus == 'Cancelled'
                            ? Row(
                                children: [
                                  SvgPicture.asset(
                                      'assets/svgIcons/cancelled_icon.svg',
                                      height: dW * 0.05),
                                  // if (workOrder.cancelledOn != null)
                                  Container(
                                    width: dW * 0.4,
                                    alignment: Alignment.centerLeft,
                                    padding: EdgeInsets.only(
                                        left: dW * 0.012, top: dW * 0.005),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                          language['cancelledOn'] +
                                              " - ${DateFormat('dd MMM yyyy').format(workOrder.cancelledOn!)}",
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
                                  ),
                                  Spacer(),
                                  Padding(
                                    padding: EdgeInsets.only(top: dW * 0.005),
                                    child: Text(
                                        workOrder.transactionStatus ==
                                                'Refund Completed'
                                            ? '\u20b9${(getRefundValue(workOrder.refundData!)).toStringAsFixed(2)} ' +
                                                language['refunded']
                                            : "\u20b9${workOrder.totalAmount.toStringAsFixed(2)} " +
                                                language['paid'],
                                        style: Theme.of(context)
                                            .textTheme
                                            .headline2!
                                            .copyWith(
                                              color:
                                                  workOrder.transactionStatus ==
                                                          'Refund Completed'
                                                      ? greenPrimary
                                                      : Colors.black,
                                              fontWeight: FontWeight.w400,
                                              fontSize: tS * headline12,
                                            )),
                                  ),
                                ],
                              )
                            : Row(
                                children: [
                                  SvgPicture.asset(
                                      'assets/svgIcons/clock_icon.svg',
                                      height: dW * 0.05),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        left: dW * 0.02, top: dW * 0.005),
                                    child: Text(
                                        language['bookingDate'] +
                                            " - ${DateFormat('dd MMM yyyy').format(workOrder.createdAt)}",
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
                                  Padding(
                                    padding: EdgeInsets.only(top: dW * 0.005),
                                    child: Text(
                                        "\u20b9${workOrder.totalAmount.toStringAsFixed(2)} paid",
                                        style: Theme.of(context)
                                            .textTheme
                                            .headline2!
                                            .copyWith(
                                              color: Colors.black,
                                              fontWeight: FontWeight.w500,
                                              fontSize: tS * headline12,
                                            )),
                                  ),
                                ],
                              ),
                    if (workOrder.serviceStatus == 'Completed' &&
                        workOrder.feedback != null) ...[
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
                            Text(language['rateService'],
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
