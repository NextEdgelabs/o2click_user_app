import 'dart:convert';
import 'dart:io';
import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/servicesModule/providers/service_provider.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:provider/provider.dart';

import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

import '../../navigation/navigators.dart';
import '../../navigation/routes.dart';

class PaymentScreen extends StatefulWidget {
  final PaymentScreenArguments args;
  PaymentScreen({required this.args});
  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late Razorpay _razorPay;

  @override
  void initState() {
    _razorPay = Razorpay();
    _razorPay.on(Razorpay.EVENT_PAYMENT_SUCCESS, paymentSuccess);
    _razorPay.on(Razorpay.EVENT_PAYMENT_ERROR, paymentError);
    // _razorPay.on(Razorpay.EVENT_EXTERNAL_WALLET, externalWallet);
    getPayment();

    super.initState();
  }

  @override
  void dispose() {
    _razorPay.clear();
    super.dispose();
  }

  void paymentError(PaymentFailureResponse error) {
    print("Error: " + error.message.toString() + error.code.toString());
    if (error.message != null) {
      pushReplacement(context, NamedRoute.failScreen);
      if (Platform.isAndroid) {
        print(error.message);
        final displayMessage = json.decode(error.message!);
        showSnackbar(displayMessage['error']['description'], Colors.red);
        return;
      } else {
        // final err = json.decode(error.message!);
        // callToastMessage("${err['error']['description']}");
        showSnackbar("${error.message}", Colors.red);
      }
    } else {
      pushReplacement(context, NamedRoute.failScreen);
    }

    Provider.of<WorkOrderProvider>(context, listen: false)
        .updateWorkOrderTransactionStatus(
      workOrderId: widget.args.workOrder.id,
      status: widget.args.convertToExpress ? '' : 'Failed',
      convertToExpressTransactionStatus:
          widget.args.convertToExpress ? 'Failed' : '',
      accessToken:
          Provider.of<AuthProvider>(context, listen: false).user.accessToken,
    );
  }

  void paymentSuccess(PaymentSuccessResponse paymentSuccessResponse) async {
    print("Success: " + paymentSuccessResponse.orderId.toString());

    if (!widget.args.convertToExpress) {
      Provider.of<WorkOrderProvider>(context, listen: false)
          .insertServiceRequest(widget.args.workOrder);

      Provider.of<WorkOrderProvider>(context, listen: false)
          .clearSavedService();
    }

    pushAndRemoveUntil(context, NamedRoute.doneScreen);
  }

  getPayment() async {
    var options = {
      'key': '${widget.args.rayzorPayId}',
      'amount': int.parse((widget.args.amount * 100).toStringAsFixed(0)),
      'name': '${widget.args.user.fullName}',
      'order_id':
          '${widget.args.rzpOrderId}', // Generate order_id using Orders API
      'description': '',
      'timeout': 120, // in seconds
      'prefill': {
        'contact': widget.args.user.phone,
        'email': widget.args.user.email,
      }
    };

    try {
      _razorPay.open(options);
    } catch (err) {
      print(err);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: CircularLoader(
              android: MediaQuery.of(context).size.width * 0.07,
              iOS: MediaQuery.of(context).size.width * 0.03),
        ),
      ),
    );
  }
}
