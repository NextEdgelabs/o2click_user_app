import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../authModule/providers/authProvider.dart';
import '../commonFunctions.dart';
import '../navigation/navigators.dart';
import '../navigation/routes.dart';
import '../workOrderModule/providers/work_order_provider.dart';
import 'circular_loader.dart';

class CustomLoadingScreen extends StatefulWidget {
  CustomLoadingScreen({this.workOrderId});
  final String? workOrderId;

  @override
  State<CustomLoadingScreen> createState() => _CustomLoadingScreenState();
}

class _CustomLoadingScreenState extends State<CustomLoadingScreen> {
  goToChatScreen() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;

    final response =
        await Provider.of<WorkOrderProvider>(context, listen: false)
            .fetchWorkOrderByOrderId(
                accessToken: user.accessToken, orderId: widget.workOrderId!);

    if (response['success']) {
      pop(context);
      push(context, NamedRoute.chatScreen, arguments: response['result']);
    } else {
      pop(context);
      showSnackbar(response['message'], Colors.red);
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.workOrderId != null) {
      goToChatScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Container(
        height: dH,
        width: dW,
        child:
            Center(child: CircularLoader(android: dW * 0.07, iOS: dW * 0.03)),
      ),
    );
  }
}
