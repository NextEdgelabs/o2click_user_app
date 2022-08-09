import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:o2click/commonWidgets/empty_widget.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../fontSizes.dart';
import '../../homeModule/widgets/service_request_tile.dart';
import '../../navigation/navigators.dart';
import '../../navigation/routes.dart';
import '../../workOrderModule/models/work_order_model.dart';
import '../../servicesModule/providers/service_provider.dart';

class ServicesByServiceStatusScreen extends StatefulWidget {
  ServicesByServiceStatusScreen({required this.status});
  final String status;

  @override
  State<ServicesByServiceStatusScreen> createState() =>
      _ServicesByServiceStatusScreenState();
}

class _ServicesByServiceStatusScreenState
    extends State<ServicesByServiceStatusScreen> {
  List<WorkOrder> workOrders = [];
  bool isFetching = false;
  fetchWorkOrdersByUserId(String type) async {
    setState(() {
      isFetching = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final serviceBody = {"type": widget.status, "userRole": "Customer"};
    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .fetchWorkOrdersByUserId(
                serviceBody: serviceBody, accessToken: user.accessToken);
    if (response['success']) {
    } else {
      showSnackbar(response['message'], Colors.red);
    }
    setState(() {
      isFetching = false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchWorkOrdersByUserId(widget.status);
  }

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    workOrders = widget.status == 'Pending'
        ? Provider.of<WorkOrderProvider>(context).pendingWorkOrders
        : widget.status == 'Completed'
            ? Provider.of<WorkOrderProvider>(context).completedWorkOrders
            : Provider.of<WorkOrderProvider>(context).cancelledWorkOrders;
    return SizedBox(
        child: isFetching
            ? Center(child: CircularLoader(android: dW * 0.07, iOS: dW * 0.03))
            : workOrders.isEmpty
                ? Column(
                    children: [
                      Center(
                          child: Padding(
                        padding: EdgeInsets.only(top: dH * 0.1),
                        child: EmptyWidget(
                            imageAsset: widget.status == 'Completed'
                                ? 'assets/images/empty_completed_orders.png'
                                : 'assets/images/empty_pending_orders.png',
                            text: widget.status == 'Pending'
                                ? 'You didn\'t have any pending service, book a service and avail discount and offers.'
                                : widget.status == 'Completed'
                                    ? 'You didn\'t have any completed service, book a service and avail discount and offers.'
                                    : 'Great! you haven\'t cancelled any service, book a service and avail discount and offers.'),
                      )),
                      Spacer(),
                      if (widget.status == 'Pending')
                        GestureDetector(
                          onTap: () => push(context, NamedRoute.servicesScreen),
                          child: Container(
                            width: dW,
                            height: dW * 0.12,
                            margin: EdgeInsets.only(
                                top: dW * 0.05, bottom: dW * 0.08),
                            padding: EdgeInsets.symmetric(
                                vertical: dW * 0.03, horizontal: dW * 0.05),
                            decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor,
                                borderRadius: BorderRadius.circular(10)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Book Services',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headline2!
                                        .copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                          fontSize: tS * headline16,
                                        )),
                                SvgPicture.asset(
                                  'assets/svgIcons/forward_arrow_long.svg',
                                  color: Colors.white,
                                  height: dW * 0.04,
                                )
                              ],
                            ),
                          ),
                        )
                    ],
                  )
                : SingleChildScrollView(
                    physics: BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics()),
                    child: Column(
                      children: [
                        ...workOrders
                            .map((ser) => ServiceRequestTile(
                                args: ServiceRequestTileArguments(
                                    workOrder: ser)))
                            .toList()
                      ],
                    )));
  }
}
