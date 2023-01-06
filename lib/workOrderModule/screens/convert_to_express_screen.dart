import 'package:flutter/material.dart';
import 'package:o2click/colors.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/servicesModule/providers/service_provider.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:provider/provider.dart';

import '../../authModule/model/userModel.dart';
import '../../authModule/providers/authProvider.dart';
import '../../commonWidgets/circular_loader.dart';
import '../../commonWidgets/custom_appbar.dart';
import '../../commonWidgets/raised_button.dart';
import '../../navigation/navigators.dart';
import '../models/work_order_model.dart';

class ConvertToExpressScreen extends StatefulWidget {
  final ConvertToExpressScreenArguments args;
  const ConvertToExpressScreen({Key? key, required this.args})
      : super(key: key);

  @override
  _ConvertToExpressScreenState createState() => _ConvertToExpressScreenState();
}

class _ConvertToExpressScreenState extends State<ConvertToExpressScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  Map language = {};
  late UserModal user;
  bool isLoading = false;
  bool isUpdatingUser = false;
  num conversionAmount = 0.0;
  num walletAmount = 0.0;
  num cashAmount = 0.0;
  num SGSTAmount = 0;
  num CGSTAmount = 0;

  late WorkOrder workOrder;
  bool isWalletApplied = false;

  divider() => Divider(thickness: 1, color: Color(0xFFD9D9D9));

  TextStyle headerStyle() => Theme.of(context).textTheme.headline2!.copyWith(
        color: Colors.black,
        fontWeight: FontWeight.w500,
        fontSize: tS * 18,
      );

  List<BoxShadow> thisBoxShadow() => [
        BoxShadow(
            offset: Offset(0, 6),
            color: Colors.grey.withOpacity(0.25),
            spreadRadius: 2,
            blurRadius: 5)
      ];

  myInit() async {
    final AuthProvider authProvider =
        Provider.of<AuthProvider>(context, listen: false);

    conversionAmount = (workOrder.price['express'] - workOrder.price['normal']);
    setState(() {
      isUpdatingUser = true;
    });
    await authProvider.isUserExists();

    SGSTAmount = (conversionAmount * (authProvider.tax / 2)) / 100;
    CGSTAmount = (conversionAmount * (authProvider.tax / 2)) / 100;
    conversionAmount = conversionAmount + SGSTAmount + CGSTAmount;

    if (user.walletBalance <= 0) {
      isWalletApplied = false;
    } else {
      isWalletApplied = true;
    }

    walletAmount = isWalletApplied
        ? (user.walletBalance >= conversionAmount)
            ? conversionAmount
            : user.walletBalance
        : 0;
    cashAmount = conversionAmount - walletAmount;

    user = authProvider.user;

    setState(() {
      isUpdatingUser = false;
    });
  }

  priceListRow(String title, num amount,
          [Color? color = Colors.black, minus = false]) =>
      Padding(
        padding: EdgeInsets.only(top: dW * 0.02),
        child: Row(
          children: [
            Text(title,
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: color,
                      fontWeight: FontWeight.w400,
                      fontSize: tS * 14,
                    )),
            Spacer(),
            Container(
              // width: dW * 0.05,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // SizedBox(
                  //   width: dW * 0.04,
                  //   child: Text(":",
                  //       style: Theme.of(context).textTheme.headline2!.copyWith(
                  //             color: color,
                  //             fontWeight: FontWeight.w400,
                  //             fontSize: tS * 14,
                  //           )),
                  // ),
                  SizedBox(
                    width: dW * 0.04,
                    child: Text(minus ? "-" : " ",
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: color,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 14,
                            )),
                  ),
                  Container(
                    width: dW * 0.15,
                    child: FittedBox(
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.scaleDown,
                      child: Text('\u20b9 ${amount.toStringAsFixed(2)}',
                          // child: Text(amountString,
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: color,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 14,
                                  )),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  priceSummaryContainer() {
    return Container(
      width: dW,
      padding: EdgeInsets.symmetric(horizontal: dW * 0.04, vertical: dW * 0.03),
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(width: 1, color: Colors.grey.withOpacity(0.12)),
          borderRadius: BorderRadius.circular(10),
          boxShadow: thisBoxShadow()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(language['paymentDetails'], style: headerStyle()),
          priceListRow(
              language['expressCharges'],
              (widget.args.workOrder.price['express'] -
                  widget.args.workOrder.price['normal']),
              Theme.of(context).primaryColor),
          priceListRow(language['subtotal'],
              workOrder.price['express'] - workOrder.price['normal']),
          priceListRow(language['sgst'], SGSTAmount),
          priceListRow(language['cgst'], CGSTAmount),
          if (isWalletApplied)
            priceListRow(
                language['walletCredits'], walletAmount, greenPrimary, true),
          Divider(thickness: 1, color: Colors.grey.withOpacity(0.6)),
          Padding(
            padding: EdgeInsets.only(
              top: dW * 0.02,
              right: dW * 0.015,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(language['totalPayable'],
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * 14,
                        )),
                Container(
                  // width: dW * 0.18,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // SizedBox(
                      //   width: dW * 0.05,
                      //   child: Text(":",
                      //       style:
                      //           Theme.of(context).textTheme.headline2!.copyWith(
                      //                 color: Theme.of(context).primaryColor,
                      //                 fontWeight: FontWeight.w500,
                      //                 fontSize: tS * 14,
                      //               )),
                      // ),
                      Container(
                        // width: dW * 0.2,
                        child: FittedBox(
                          alignment: Alignment.centerRight,
                          fit: BoxFit.scaleDown,
                          child: Text('\u20b9 ${cashAmount.toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * 16,
                                  )),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  convertToExpress() async {
    setState(() => isLoading = true);
    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .convertToExpress(accessToken: user.accessToken, body: {
      'workOrderId': workOrder.id,
      'cashAmount': cashAmount,
      'walletAmount': walletAmount,
      'customerId': user.id,
    });

    if (response['success']) {
      if (cashAmount > 0) {
        if (Provider.of<AuthProvider>(context, listen: false).razorPayId ==
            '') {
          await Provider.of<AuthProvider>(context, listen: false)
              .getAppConfig("Razorpay");
        }

        push(context, NamedRoute.paymentScreen,
            arguments: PaymentScreenArguments(
                amount: cashAmount,
                rayzorPayId: Provider.of<AuthProvider>(context, listen: false)
                    .razorPayId,
                rzpOrderId: response['rzpOrderId'],
                workOrder: workOrder,
                convertToExpress: true,
                user: user));
        //
      } else {
        push(context, NamedRoute.doneScreen,
            arguments:
                DoneScreenArguments(message: language['convertedToExpress']));
      }
      //
    } else {
      Provider.of<AuthProvider>(context, listen: false)
          .isUserExists(phone: user.phone);

      if (response['completed'] != null) {
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .fetchSingleWorkOrderById(
          accessToken: user.accessToken,
          orderId: workOrder.id,
        );
      }
      showSnackbar(response['message'] ?? 'Failed to convert', Colors.red);
    }

    setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();
    workOrder = widget.args.workOrder;
    myInit();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    user = Provider.of<AuthProvider>(context).user;

    walletAmount = isWalletApplied
        ? (user.walletBalance >= conversionAmount)
            ? conversionAmount
            : user.walletBalance
        : 0;
    cashAmount = conversionAmount - walletAmount;

    PreferredSizeWidget? appBar = CustomAppBar(
      title: language['expressService'],
      deviceWidth: dW,
      elevation: 1.0,
    );

    return Scaffold(
      appBar: appBar,
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Container(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: dW * 0.05),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: dW * 0.05),
                      Text('${workOrder.service.name} ' + language['service'],
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: greyTextColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: tS * 17,
                                  )),
                      SizedBox(height: dW * 0.025),
                      Text('Convert from Normal to Express', //adaptLang
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: greyTextColor2,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * 16,
                                  )),
                      SizedBox(height: dW * 0.035),
                      Row(
                        children: [
                          Text(language['expressService'] + ' : ',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: greyTextColor,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * 18,
                                  )),
                          SizedBox(width: dW * 0.015),
                          Text(
                              '\u20B9 ' +
                                  convertAmountString(
                                      workOrder.price['express'] -
                                          workOrder.price['normal'].toDouble()),
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: greenPrimary,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * 18,
                                  )),
                        ],
                      ),
                      Padding(
                          padding: EdgeInsets.symmetric(vertical: dW * 0.035),
                          child: divider()),
                      Container(
                          width: dW,
                          padding: EdgeInsets.only(
                            left: dW * 0.04,
                            right: dW * 0.04,
                            top: dW * 0.03,
                            bottom: dW * 0.02,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                                width: 1, color: Colors.grey.withOpacity(0.12)),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: thisBoxShadow(),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(language['payUsingWallet'],
                                  style: headerStyle()),
                              Padding(
                                padding: EdgeInsets.only(top: dW * 0.01),
                                child: Row(
                                  children: [
                                    Text(
                                      language['availableCredits'] + '  :   ',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline1!
                                          .copyWith(
                                            fontWeight: FontWeight.w400,
                                            fontSize: tS * 16,
                                            color: greyTextColor2,
                                          ),
                                    ),
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Container(
                                        alignment: Alignment.centerLeft,
                                        width: dW * 0.2,
                                        child: Text(
                                          // '\u20B9 ${(user.walletBalance)}',
                                          '\u20B9 ${convertAmountString(user.walletBalance.toDouble())}',
                                          maxLines: 1,
                                          style: Theme.of(context)
                                              .textTheme
                                              .headline1!
                                              .copyWith(
                                                fontWeight: FontWeight.w500,
                                                fontSize: tS * 16,
                                                color: Theme.of(context)
                                                    .primaryColor,
                                              ),
                                        ),
                                      ),
                                    ),
                                    Spacer(),
                                    Switch.adaptive(
                                      materialTapTargetSize:
                                          MaterialTapTargetSize.padded,
                                      value: isWalletApplied,
                                      onChanged: (val) => user.walletBalance <=
                                              0
                                          ? showSnackbar(
                                              language['insufficientBalance'],
                                              Colors.red)
                                          : setState(() {
                                              isWalletApplied =
                                                  !isWalletApplied;
                                            }),
                                      activeColor: Color(0xFF3B82F6),
                                    ),
                                  ],
                                ),
                              )
                            ],
                          )),
                      Padding(
                        padding:
                            EdgeInsets.only(bottom: dW * 0.02, top: dW * 0.08),
                        child: priceSummaryContainer(),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: dW * 0.03,
                  horizontal: dW * 0.05,
                ),
                child: buildRaisedButton(
                  dW,
                  dW * 0.12,
                  convertToExpress,
                  isLoading
                      ? circularForButton(dW * 0.05)
                      : Text(
                          cashAmount <= 0
                              ? language['convertToExpress']
                              : language['pay'] +
                                  ' \u20B9${cashAmount.toStringAsFixed(2)} ' +
                                  language['andConvert'],
                          style:
                              Theme.of(context).textTheme.headline2?.copyWith(
                                    fontSize: tS * 17,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: .50,
                                    color: Colors.white,
                                  ),
                        ),
                  TargetPlatform.android,
                  Theme.of(context).primaryColor,
                  10,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
