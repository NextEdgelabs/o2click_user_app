import 'package:flutter/material.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/homeModule/widgets/service_request_tile.dart';
import 'package:o2click/servicesModule/models/service_request_model.dart';
import 'package:o2click/servicesModule/providers/service_provider.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../fontSizes.dart';

class ServiceStatusScreen extends StatefulWidget {
  ServiceStatusScreen();

  @override
  State<ServiceStatusScreen> createState() => _ServiceStatusScreenState();
}

class _ServiceStatusScreenState extends State<ServiceStatusScreen>
    with SingleTickerProviderStateMixin {
  late List<bool> isSelected;
  late TabController tabBarController;
  List<ServiceRequest> pendingServiceRequests = [];
  List<ServiceRequest> completedServiceRequests = [];
  bool isFetching = false;
  String selectedTab = 'pending';

  fetchServiceRequestsByUserId(String type) async {
    setState(() {
      isFetching = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final serviceBody = {"$type": true};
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
    isSelected = [true, false];
    tabBarController = TabController(length: 2, vsync: this);
    tabBarController.addListener(onTabChanged);
    fetchServiceRequestsByUserId("pending");
    super.initState();
  }

  onTabChanged() {
    if (tabBarController.index == 0 && selectedTab == 'completed') {
      setState(() {
        selectedTab = 'pending';
      });
      fetchServiceRequestsByUserId("pending");
    } else if (tabBarController.index == 1 && selectedTab == 'pending') {
      setState(() {
        selectedTab = 'completed';
      });
      fetchServiceRequestsByUserId("completed");
    }
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    tabBarController.removeListener(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    pendingServiceRequests =
        Provider.of<ServiceProvider>(context).pendingServiceRequests;
    completedServiceRequests =
        Provider.of<ServiceProvider>(context).completedServiceRequests;
    return GestureDetector(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: customAppBar(context: context, text: 'Service Status'),
        body: Container(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            SizedBox(height: dW * 0.06),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                              offset: Offset(0, 6),
                              color: Colors.grey.withOpacity(0.2),
                              spreadRadius: 1,
                              blurRadius: 8)
                        ],
                        color: Colors.white,
                      ),
                      width: dW * 0.91,
                      height: dW * 0.13,
                      child: TabBar(
                        indicatorColor: Colors.transparent,
                        controller: tabBarController,
                        padding: EdgeInsets.zero,
                        labelPadding: EdgeInsets.zero,
                        indicatorPadding: EdgeInsets.zero,
                        tabs: [
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0, left: 4.0),
                            child: Container(
                              width: dW * 0.43,
                              height: dW * 0.1,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: tabBarController.index == 0
                                      ? Theme.of(context).primaryColor
                                      : Colors.transparent),
                              child: Center(
                                child: Text(
                                  "Pending",
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline5!
                                      .copyWith(
                                          fontSize: tS * headline16,
                                          fontWeight: FontWeight.w400,
                                          color: tabBarController.index == 0
                                              ? Colors.white
                                              : Colors.black),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding:
                                const EdgeInsets.only(top: 4.0, right: 4.0),
                            child: Container(
                              width: dW * 0.43,
                              height: dW * 0.1,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: tabBarController.index == 1
                                      ? Theme.of(context).primaryColor
                                      : Colors.transparent),
                              child: Center(
                                child: Text(
                                  "Completed",
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline5!
                                      .copyWith(
                                          fontSize: tS * headline16,
                                          fontWeight: FontWeight.w400,
                                          color: tabBarController.index == 1
                                              ? Colors.white
                                              : Colors.black),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: dW * 0.02),
            Expanded(
                child: Padding(
              padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
              child: SizedBox(
                  child: isFetching
                      ? Center(
                          child: CircularLoader(
                              android: dW * 0.07, iOS: dW * 0.03))
                      : tabBarController.index == 0 &&
                              pendingServiceRequests.isEmpty
                          ? Center(
                              child: Text('No pending services available',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline2!
                                      .copyWith(
                                        color: Colors.grey.withOpacity(0.7),
                                        fontWeight: FontWeight.w500,
                                        fontSize: tS * headline14,
                                      )))
                          : tabBarController.index == 1 &&
                                  completedServiceRequests.isEmpty
                              ? Center(
                                  child: Text('No completed services available',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline2!
                                          .copyWith(
                                            color: Colors.grey.withOpacity(0.7),
                                            fontWeight: FontWeight.w500,
                                            fontSize: tS * headline14,
                                          )))
                              : SingleChildScrollView(
                                  child: tabBarController.index == 0
                                      ? Column(
                                          children: [
                                            ...pendingServiceRequests
                                                .map((ser) =>
                                                    ServiceRequestTile(
                                                        serviceRequest: ser))
                                                .toList()
                                          ],
                                        )
                                      : Column(
                                          children: [
                                            ...completedServiceRequests
                                                .map((ser) =>
                                                    ServiceRequestTile(
                                                        serviceRequest: ser))
                                                .toList()
                                          ],
                                        ))),
            ))
          ]),
        ),
      ),
    );
  }
}
