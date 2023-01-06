import 'package:flutter/material.dart';
import 'package:o2click/accountModule/screens/work_orders_list.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:provider/provider.dart';
import '../../authModule/providers/authProvider.dart';
import '../../fontSizes.dart';

class WorkOrdersScreen extends StatefulWidget {
  WorkOrdersScreen();

  @override
  State<WorkOrdersScreen> createState() => _WorkOrdersScreenState();
}

class _WorkOrdersScreenState extends State<WorkOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabBarController;
  Map language = {};

  @override
  void initState() {
    super.initState();

    tabBarController = TabController(length: 3, vsync: this);
    tabBarController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    super.dispose();
    tabBarController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return GestureDetector(
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: customAppBar(context: context, text: language['serviceOrders']),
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
                                  language['pending'],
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
                                  language['completed'],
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
                                  language['cancelled'],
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
                    child: TabBarView(
                      controller: tabBarController,
                      children: [
                        WorkOrdersList(status: 'Pending'),
                        WorkOrdersList(status: 'Completed'),
                        WorkOrdersList(status: 'Cancelled'),
                      ],
                    )))
          ]),
        ),
      ),
    );
  }
}
