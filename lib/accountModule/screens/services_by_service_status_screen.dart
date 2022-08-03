import 'package:flutter/material.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../fontSizes.dart';
import '../../homeModule/widgets/service_request_tile.dart';
import '../../workOrderModule/models/service_request_model.dart';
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
    final serviceBody = {"type": widget.status};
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
                ? Center(
                    child: Text(
                        'No ${widget.status.toLowerCase()} services available',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.grey.withOpacity(0.7),
                              fontWeight: FontWeight.w500,
                              fontSize: tS * headline14,
                            )))
                : SingleChildScrollView(
                    child: Column(
                    children: [
                      ...workOrders
                          .map((ser) => ServiceRequestTile(
                              args:
                                  ServiceRequestTileArguments(workOrder: ser)))
                          .toList()
                    ],
                  )));
  }
}
