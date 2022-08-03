import 'package:flutter/material.dart';
import 'package:o2click/accountModule/screens/services_by_service_status_screen.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/homeModule/widgets/service_request_tile.dart';
import 'package:o2click/workOrderModule/models/service_request_model.dart';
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
  late TabController tabBarController;

  @override
  void initState() {
    tabBarController = TabController(length: 3, vsync: this);
    tabBarController.addListener(() {
      setState(() {});
    });
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    tabBarController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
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
                              width: dW * 0.3,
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
                                          fontSize: tS * headline15,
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
                              width: dW * 0.3,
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
                                          fontSize: tS * headline15,
                                          fontWeight: FontWeight.w400,
                                          color: tabBarController.index == 1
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
                              width: dW * 0.3,
                              height: dW * 0.1,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: tabBarController.index == 2
                                      ? Theme.of(context).primaryColor
                                      : Colors.transparent),
                              child: Center(
                                child: Text(
                                  "Cancelled",
                                  style: Theme.of(context)
                                      .textTheme
                                      .headline5!
                                      .copyWith(
                                          fontSize: tS * headline15,
                                          fontWeight: FontWeight.w400,
                                          color: tabBarController.index == 2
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
                    child: TabBarView(controller: tabBarController, children: [
                      ServicesByServiceStatusScreen(status: 'Pending'),
                      ServicesByServiceStatusScreen(status: 'Completed'),
                      ServicesByServiceStatusScreen(status: 'Cancelled'),
                    ])))
          ]),
        ),
      ),
    );
  }
}
