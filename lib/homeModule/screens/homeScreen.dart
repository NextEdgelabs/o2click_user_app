import 'dart:convert';

import 'package:badges/badges.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/commonWidgets/empty_widget.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/homeModule/models/promotional_banner_model.dart';
import 'package:o2click/homeModule/providers/homeProvider.dart';
import 'package:o2click/homeModule/widgets/work_order_tile.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/workOrderModule/models/work_order_model.dart';
import 'package:o2click/servicesModule/providers/service_provider.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../chatModule/screens/chat_screen.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/custom_banner.dart';
import '../../commonWidgets/custom_loader_screen.dart';
import '../../commonWidgets/localNotificationService.dart';
import '../../fontSizes.dart';
import '../../main.dart';
import '../../navigation/navigators.dart';
import '../../notificationModule/providers/notificationProvider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;
  int myIndex = 0;
  final _carouselController = CarouselController();
  bool isFetchingOrders = false;
  bool isFetchingBanners = false;
  List<PromotionalBanner> banners = [];
  List<WorkOrder> workOrders = [];

  fetchWorkOrdersByUserId() async {
    setState(() {
      isFetchingOrders = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final serviceBody = {"type": '', "userRole": "Customer"};
    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .fetchWorkOrdersByUserId(
                serviceBody: serviceBody, accessToken: user.accessToken);
    if (response['success']) {
    } else {
      showSnackbar(response['message'], Colors.red);
    }
    setState(() {
      isFetchingOrders = false;
    });
  }

  showBanners() {
    return Column(children: [
      Container(
        margin: EdgeInsets.only(
            top: dW * 0.04,
            bottom: dW * 0.005,
            left: dW * 0.017,
            right: dW * 0.017),
        height: dW * 0.4,
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              child: CarouselSlider(
                carouselController: _carouselController,
                options: CarouselOptions(
                    aspectRatio: 1,
                    autoPlay: true,
                    viewportFraction: 0.94,
                    autoPlayCurve: Curves.fastOutSlowIn,
                    enableInfiniteScroll: banners.length > 1,
                    enlargeCenterPage: true,
                    autoPlayAnimationDuration: Duration(milliseconds: 900),
                    autoPlayInterval: Duration(seconds: 6),
                    onPageChanged: (index, _) {
                      setState(() {
                        myIndex = index;
                      });
                    }),
                items: [...banners.map((banner) => Banners(banner: banner))],

                // images.map((data) => Banners()),
              ),
            ),
          ],
        ),
      ),
      if (banners.length > 1)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: banners.map((banner) {
            int index = banners.indexWhere((b) => b.id == banner.id);
            return Container(
              width: index == myIndex ? 15 : 7.0,
              height: 7.0,
              margin: EdgeInsets.only(
                top: 10.0,
                left: 2,
                right: 2,
                bottom: 0.15,
              ),
              decoration: index == myIndex
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: Theme.of(context).primaryColor,
                    )
                  : BoxDecoration(
                      shape: BoxShape.circle,
                      color: Theme.of(context).primaryColor.withOpacity(0.3)),
            );
          }).toList(),
        )
    ]);
  }

  fetchNewNotifcationCount() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final response =
        await Provider.of<NotificationProvider>(context, listen: false)
            .fetchNewNotifcationCount(accessToken: user.accessToken);
    // if (response['success']) {
    // } else {
    //   // showSnackbar(response['message'], Colors.red);
    // }
  }

  notificationIcon() {
    return Container(
      padding: EdgeInsets.all(3),
      color: Colors.transparent,
      child: SvgPicture.asset('assets/svgIcons/notification_icon.svg'),
    );
  }

  fetchBanners() async {
    setState(() {
      isFetchingBanners = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final response = await Provider.of<HomeProvider>(context, listen: false)
        .fetchBanners(accessToken: user.accessToken);
    if (response['success']) {
      setState(() {
        isFetchingBanners = false;
      });
    } else {
      fetchBanners();
    }
  }

  @override
  void initState() {
    super.initState();
    fetchBanners();
    fetchWorkOrdersByUserId();
    fetchNewNotifcationCount();
    // initNotifications();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    final language = Provider.of<AuthProvider>(context).selectedLanguage;
    UserModal user = Provider.of<AuthProvider>(context).user;
    banners = Provider.of<HomeProvider>(context).banners;
    workOrders = Provider.of<WorkOrderProvider>(context).workOrders;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: dW * 0.04,
                vertical: dW * 0.02,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => push(context, NamedRoute.editProfileScreen),
                    child: getProfilePic(
                        context: context,
                        name: user.fullName,
                        avatar: user.avatar,
                        radius: dW * 0.12,
                        tS: tS),
                  ),
                  GestureDetector(
                    onTap: () => push(context, NamedRoute.notificationScreen),
                    child: Consumer<NotificationProvider>(
                      builder: (context, notiData, _) =>
                          notiData.newNotificationCount <= 0
                              ? notificationIcon()
                              : Badge(
                                  ignorePointer: true,
                                  shape: BadgeShape.square,
                                  borderRadius: BorderRadius.circular(15),
                                  badgeColor: Theme.of(context).primaryColor,
                                  badgeContent: Center(
                                    child: Text(
                                      notiData.newNotificationCount > 99
                                          ? "99+"
                                          : notiData.newNotificationCount < 10
                                              ? '${notiData.newNotificationCount}   '
                                              : notiData.newNotificationCount
                                                  .toString(),
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: tS * 8,
                                          fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                  position: notiData.newNotificationCount < 10
                                      ? BadgePosition.topEnd(top: 0, end: -7)
                                      : BadgePosition.topEnd(top: 0, end: -7),
                                  child: notificationIcon(),
                                ),
                    ),
                  )
                ],
              ),
            ),
            Divider(
                height: 1, thickness: 0.8, color: Colors.grey.withOpacity(0.2)),
            Expanded(
              child: Container(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      if (banners.isNotEmpty) showBanners(),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: dW * 0.05),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(
                                  top: dW * 0.07, bottom: dW * 0.08),
                              child: ElevatedButton(
                                onPressed: () =>
                                    push(context, NamedRoute.servicesScreen),
                                style: ElevatedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                        vertical: dW * 0.04),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15))),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(language['bookServices'],
                                        style: Theme.of(context)
                                            .textTheme
                                            .headline2!
                                            .copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: tS * 26,
                                            )),
                                    Padding(
                                      padding: EdgeInsets.only(
                                        left: dW * 0.03,
                                        // top: dW * 0.005,
                                      ),
                                      child: SvgPicture.asset(
                                        'assets/svgIcons/forward_arrow_long.svg',
                                        color: Colors.white,
                                        height: dW * 0.04,
                                      ),
                                      // child: Icon(
                                      //   Icons.arrow_forward_ios_rounded,
                                      // ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            // GestureDetector(
                            //   onTap: () =>
                            //       push(context, NamedRoute.servicesScreen),
                            //   child: Container(
                            //     width: dW,
                            //     height: dW * 0.12,
                            //     margin: EdgeInsets.only(
                            //         top: dW * 0.07, bottom: dW * 0.08),
                            //     padding: EdgeInsets.symmetric(
                            //         vertical: dW * 0.03, horizontal: dW * 0.05),
                            //     decoration: BoxDecoration(
                            //         color: Theme.of(context).primaryColor,
                            //         borderRadius: BorderRadius.circular(10)),
                            //     child: Row(
                            //       mainAxisAlignment:
                            //           MainAxisAlignment.spaceBetween,
                            //       children: [
                            //         Text(language['bookServices'],
                            //             style: Theme.of(context)
                            //                 .textTheme
                            //                 .headline2!
                            //                 .copyWith(
                            //                   color: Colors.white,
                            //                   fontWeight: FontWeight.w500,
                            //                   fontSize: tS * headline16,
                            //                 )),
                            //         SvgPicture.asset(
                            //           'assets/svgIcons/forward_arrow_long.svg',
                            //           color: Colors.white,
                            //           height: dW * 0.04,
                            //         )
                            //       ],
                            //     ),
                            //   ),
                            // ),
                            Text(language['yourServiceOrders'],
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.black,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline18,
                                    )),
                            if (workOrders.isEmpty || isFetchingOrders)
                              Padding(
                                padding: EdgeInsets.only(
                                    top: dW * (isFetchingOrders ? 0.3 : 0.1)),
                                child: Center(
                                    child: isFetchingOrders
                                        ? CircularLoader(
                                            android: dW * 0.07, iOS: dW * 0.03)
                                        : Padding(
                                            padding: EdgeInsets.only(
                                                bottom: dW * 0.1),
                                            child: EmptyWidget(
                                                imageAsset:
                                                    'assets/images/empty_pending_orders.png',
                                                text: language[
                                                    'noBookedService']),
                                          )),
                              ),
                            if (workOrders.isNotEmpty && !isFetchingOrders) ...[
                              ...workOrders
                                  .map((workOrder) => WorkOrderTile(
                                      args: WorkOrderTileArguments(
                                          workOrder: workOrder,
                                          fromHomeScreen: true)))
                                  .toList(),
                              SizedBox(height: dW * 0.06)
                            ]
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
