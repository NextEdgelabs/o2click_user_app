import 'package:flutter/material.dart';
import 'package:o2click/colors.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/servicesModule/providers/service_provider.dart';
import 'package:provider/provider.dart';

import '../../authModule/model/userModel.dart';
import '../../authModule/providers/authProvider.dart';
import '../../commonWidgets/custom_appbar.dart';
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
  bool isUpdatingUser = false;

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
    setState(() {
      isUpdatingUser = true;
    });
    await Provider.of<AuthProvider>(context, listen: false).isUserExists();
    setState(() {
      isUpdatingUser = false;
    });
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
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: dW * 0.05),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: dW * 0.05),
                Text('${workOrder.service.name} Service',
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: greyTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: tS * 17,
                        )),
                SizedBox(height: dW * 0.025),
                Text('Convert from Normal to Express', //adaptLang
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: greyTextColor2,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * 16,
                        )),
                SizedBox(height: dW * 0.035),
                Row(
                  children: [
                    Text(language['expressService'] + ' :',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: greyTextColor,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * 18,
                            )),
                    SizedBox(width: dW * 0.015),
                    Text(
                        '\u20B9 ' +
                            convertAmountString(
                                workOrder.service.price['express'].toDouble()),
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: greenPrimary,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * 18,
                            )),
                  ],
                ),
                Padding(
                    padding: EdgeInsets.symmetric(vertical: dW * 0.03),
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
                        Text(language['payUsingWallet'], style: headerStyle()),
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
                                          color: Theme.of(context).primaryColor,
                                        ),
                                  ),
                                ),
                              ),
                              Spacer(),
                              Switch.adaptive(
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                value: isWalletApplied,
                                onChanged: (val) => user.walletBalance <= 0
                                    ? showSnackbar(
                                        language['insufficientBalance'],
                                        Colors.red)
                                    : setState(() {
                                        isWalletApplied = !isWalletApplied;
                                      }),
                                activeColor: Color(0xFF3B82F6),
                              ),
                            ],
                          ),
                        )
                      ],
                    )),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
