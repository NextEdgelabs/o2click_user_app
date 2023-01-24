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
import '../../homeModule/widgets/work_order_tile.dart';
import '../../navigation/navigators.dart';
import '../../navigation/routes.dart';
import '../../workOrderModule/models/work_order_model.dart';

class WorkOrdersList extends StatefulWidget {
  WorkOrdersList({required this.status});
  final String status;

  @override
  State<WorkOrdersList> createState() => _WorkOrdersListState();
}

class _WorkOrdersListState extends State<WorkOrdersList> {
  //
  List<WorkOrder> workOrders = [];
  bool isFetching = false;
  bool isLazyLoading = false;
  Map language = {};
  final ScrollController _scrollController = ScrollController();

  fetchWorkOrdersByUserId(String type, {bool refresh = false}) async {
    if (refresh)
      setState(() {
        isFetching = true;
      });
    final user = Provider.of<AuthProvider>(context, listen: false).user;

    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .fetchWorkOrdersByUserId(
                type: type, accessToken: user.accessToken, refresh: refresh);

    if (response['success']) {
    } else {
      showSnackbar(response['message'], Colors.red);
    }
    setState(() {
      isFetching = false;
    });
  }

  lazyLoad() async {
    if (_scrollController.position.extentAfter == 0) {
      setState(() {
        isLazyLoading = true;
      });
      await fetchWorkOrdersByUserId(widget.status);
      setState(() {
        isLazyLoading = false;
      });
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification is ScrollEndNotification) {
      lazyLoad();
    }
    return false;
  }

  @override
  void initState() {
    super.initState();

    Provider.of<WorkOrderProvider>(context, listen: false)
        .clearOrders(widget.status);
    fetchWorkOrdersByUserId(widget.status, refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;
    workOrders = widget.status == 'Pending'
        ? Provider.of<WorkOrderProvider>(context).pendingWorkOrders
        : widget.status == 'Completed'
            ? Provider.of<WorkOrderProvider>(context).completedWorkOrders
            : Provider.of<WorkOrderProvider>(context).cancelledWorkOrders;
    return SizedBox(
        child: isFetching
            ? Center(child: CircularLoader(android: dW * 0.07, iOS: dW * 0.03))
            : workOrders.isEmpty
                ? RefreshIndicator(
                    color: Theme.of(context).primaryColor,
                    onRefresh: () =>
                        fetchWorkOrdersByUserId(widget.status, refresh: true),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView(
                            physics: const BouncingScrollPhysics(
                                parent: AlwaysScrollableScrollPhysics()),
                            children: [
                              Center(
                                  child: Padding(
                                padding: EdgeInsets.only(top: dH * 0.1),
                                child: EmptyWidget(
                                    imageAsset: widget.status == 'Completed'
                                        ? 'assets/images/empty_completed_orders.png'
                                        : 'assets/images/empty_pending_orders.png',
                                    text: widget.status == 'Pending'
                                        ? 'You don\'t have any pending service, book a service and avail discount and offers.'
                                        : widget.status == 'Completed'
                                            ? 'You don\'t have any completed service, book a service and avail discount and offers.'
                                            : 'Great! you haven\'t cancelled any service, book a service and avail discount and offers.'),
                              )),
                            ],
                          ),
                        ),
                        if (widget.status == 'Pending')
                          GestureDetector(
                            onTap: () =>
                                push(context, NamedRoute.servicesScreen),
                            child: Container(
                              width: dW,
                              height: dW * 0.14,
                              margin: EdgeInsets.only(
                                  top: dW * 0.05, bottom: dW * 0.08),
                              padding: EdgeInsets.symmetric(
                                  vertical: dW * 0.03, horizontal: dW * 0.05),
                              decoration: BoxDecoration(
                                  color: Theme.of(context).primaryColor,
                                  borderRadius: BorderRadius.circular(10)),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(language['bookServices'],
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
                    ),
                  )
                : RefreshIndicator(
                    color: Theme.of(context).primaryColor,
                    onRefresh: () =>
                        fetchWorkOrdersByUserId(widget.status, refresh: true),
                    child: NotificationListener<ScrollNotification>(
                        onNotification: _handleScrollNotification,
                        child: ListView(
                          controller: _scrollController,
                          physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics()),
                          children: [
                            ListView.builder(
                                physics: const BouncingScrollPhysics(
                                    parent: NeverScrollableScrollPhysics()),
                                // padding: screenHorizontalPadding(dW),
                                shrinkWrap: true,
                                itemCount: workOrders.length,
                                itemBuilder: ((context, i) => WorkOrderTile(
                                    args: WorkOrderTileArguments(
                                        workOrder: workOrders[i],
                                        from: widget.status)))),
                            if (isLazyLoading) lazyLoader(dW),
                            SizedBox(height: dW * 0.2),
                          ],
                        )),
                  ));
  }
}
