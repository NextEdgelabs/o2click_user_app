import 'package:flutter/material.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../fontSizes.dart';
import '../../homeModule/widgets/service_request_tile.dart';
import '../../servicesModule/models/service_request_model.dart';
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
  List<ServiceRequest> serviceRequests = [];
  bool isFetching = false;
  fetchServiceRequestsByUserId(String type) async {
    setState(() {
      isFetching = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final serviceBody = {"type": widget.status};
    final response = await Provider.of<ServiceProvider>(context, listen: false)
        .fetchServiceRequestsByUserId(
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
    fetchServiceRequestsByUserId(widget.status);
  }

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    serviceRequests = widget.status == 'Pending'
        ? Provider.of<ServiceProvider>(context).pendingServiceRequests
        : widget.status == 'Completed'
            ? Provider.of<ServiceProvider>(context).completedServiceRequests
            : Provider.of<ServiceProvider>(context).cancelledServiceRequests;
    return SizedBox(
        child: isFetching
            ? Center(child: CircularLoader(android: dW * 0.07, iOS: dW * 0.03))
            : serviceRequests.isEmpty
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
                      ...serviceRequests
                          .map((ser) => ServiceRequestTile(
                              args: ServiceRequestTileArguments(
                                  serviceRequest: ser)))
                          .toList()
                    ],
                  )));
  }
}
