import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/servicesModule/models/service_request_model.dart';

import '../../fontSizes.dart';

class ServiceRequestTile extends StatelessWidget {
  ServiceRequestTile({required this.args});
  final ServiceRequestTileArguments args;

  Color get serviceStatusColor {
    if (args.serviceRequest.serviceStatus == 'Completed') {
      return Colors.green;
    } else if (args.serviceRequest.serviceStatus == 'Pending') {
      return Colors.yellow.shade700;
    } else if (args.serviceRequest.serviceStatus == 'Stuck') {
      return Colors.orange.shade700;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    double dH = MediaQuery.of(context).size.height;
    double dW = MediaQuery.of(context).size.width;
    double tS = MediaQuery.of(context).textScaleFactor;
    return GestureDetector(
      onTap: () => push(context, NamedRoute.serivceRequestDetailsScreen,
          arguments: ServiceRequestDetailsScreenArguments(
              serviceRequest: args.serviceRequest,
              fromHomeScreen: args.fromHomeScreen)),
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
        padding:
            EdgeInsets.symmetric(vertical: dW * 0.05, horizontal: dW * 0.05),
        child: Column(children: [
          Row(
            children: [
              Text('${args.serviceRequest.service.name} Service',
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                        fontSize: tS * headline14,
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
                child: Text(args.serviceRequest.serviceStatus,
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: serviceStatusColor,
                          fontWeight: FontWeight.w400,
                          fontSize: tS * headline12,
                        )),
              )
            ],
          ),
          if (args.serviceRequest.documents != null &&
              args.serviceRequest.documents!.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: dW * 0.03, bottom: dW * 0.02),
              child: Row(
                children: [
                  SvgPicture.asset('assets/svgIcons/document_icon.svg',
                      height: dW * 0.05),
                  Padding(
                    padding: EdgeInsets.only(left: dW * 0.02),
                    child: Text(
                        "Document x ${args.serviceRequest.documents!.length}",
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * headline12,
                            )),
                  ),
                ],
              ),
            ),
          if (args.serviceRequest.audioNotes != null &&
              args.serviceRequest.audioNotes!.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: dW * 0.015, bottom: dW * 0.02),
              child: Row(
                children: [
                  SvgPicture.asset('assets/svgIcons/audio_note_icon_thick.svg',
                      height: dW * 0.05),
                  Padding(
                    padding: EdgeInsets.only(left: dW * 0.02),
                    child: Text(
                        "Audio Notes x ${args.serviceRequest.audioNotes!.length}",
                        style: Theme.of(context).textTheme.headline2!.copyWith(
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
          args.serviceRequest.serviceStatus == 'Completed'
              ? Row(
                  children: [
                    SvgPicture.asset('assets/svgIcons/complete_icon.svg',
                        height: dW * 0.05),
                    if (args.serviceRequest.completedOn != null)
                      Padding(
                        padding: EdgeInsets.only(left: dW * 0.02),
                        child: Text(
                            "${DateFormat('dd MMM yyyy').format(args.serviceRequest.completedOn!)}",
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black.withOpacity(0.8),
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * headline12,
                                    )),
                      ),
                    Spacer(),
                    Text("\u20b9${args.serviceRequest.amount} paid",
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * headline12,
                            )),
                  ],
                )
              : args.serviceRequest.serviceStatus == 'Cancelled'
                  ? Row(
                      children: [
                        SvgPicture.asset('assets/svgIcons/cancelled_icon.svg',
                            height: dW * 0.05),
                        if (args.serviceRequest.cancelledOn != null)
                          Padding(
                            padding: EdgeInsets.only(left: dW * 0.02),
                            child: Text(
                                "Cancelled on - ${DateFormat('dd MMM yyyy').format(args.serviceRequest.cancelledOn!)}",
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.black.withOpacity(0.8),
                                      fontWeight: FontWeight.w400,
                                      fontSize: tS * headline12,
                                    )),
                          ),
                        Spacer(),
                        Text("\u20b9${args.serviceRequest.amount} paid",
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline12,
                                    )),
                      ],
                    )
                  : Row(
                      children: [
                        SvgPicture.asset('assets/svgIcons/clock_icon.svg',
                            height: dW * 0.05),
                        Padding(
                          padding: EdgeInsets.only(left: dW * 0.02),
                          child: Text(
                              "Due date - ${DateFormat('dd MMM yyyy').format(args.serviceRequest.dueDate)}",
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Colors.black.withOpacity(0.8),
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * headline12,
                                  )),
                        ),
                        Spacer(),
                        Text("\u20b9${args.serviceRequest.amount} paid",
                            style:
                                Theme.of(context).textTheme.headline2!.copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline12,
                                    )),
                      ],
                    ),
        ]),
      ),
    );
  }
}
