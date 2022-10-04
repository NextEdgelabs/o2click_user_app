import 'package:flutter/material.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:provider/provider.dart';
import '../authModule/model/userModel.dart';
import '../main.dart';
import '../navigation/arguments.dart';
import '../navigation/navigators.dart';
import '../workOrderModule/screens/work_order_details_screen.dart';
import 'circular_loader.dart';

class LoadingScreen extends StatefulWidget {
  final LoadingScreenArguments args;
  const LoadingScreen({Key? key, required this.args}) : super(key: key);

  @override
  _LoadingScreenState createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;

  late UserModal user;
  bool isLoading = true;

  fetchAndNavigateToOrder() async {
    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .fetchSingleWorkOrderById(
                orderId: widget.args.featureId, accessToken: user.accessToken);

    if (response['success']) {
      pushReplacement(context, NamedRoute.serivceRequestDetailsScreen,
          arguments:
              WorkOrderDetailsScreenArguments(workOrder: response['result']));
    } else {
      showSnackbar('Order not found', Colors.red);
      pop(context);
    }
  }

  checkFeature() {
    try {
      switch (widget.args.feature) {
        case 'Order':
          fetchAndNavigateToOrder();
          break;
        default:
          navigatorKey.currentState!.pop();
          break;
      }
    } catch (e) {
      pop(context);
    }
  }

  @override
  void initState() {
    super.initState();
    user = Provider.of<AuthProvider>(context, listen: false).user;
    checkFeature();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        height: dH,
        width: dW,
        child: Center(
          child: CircularLoader(android: dW * 0.07, iOS: 11.0),
        ),
      ),
    );
  }
}
