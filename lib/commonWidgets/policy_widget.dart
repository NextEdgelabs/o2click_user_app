import 'dart:io' show Platform;
import '../../authModule/providers/authProvider.dart';
import 'circular_loader.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import 'custom_appbar.dart';

class PolicyWidget extends StatefulWidget {
  final String state;
  PolicyWidget({
    required this.state,
  });

  @override
  PpolicyWidgetState createState() => PpolicyWidgetState();
}

class PpolicyWidgetState extends State<PolicyWidget> {
  double textScale = 0.0;
  double deviceHeight = 0.0;
  double deviceWidth = 0.0;
  bool isLoading = true;
  var data;
  @override
  void initState() {
    super.initState();
    fetchPolicy();
  }

  fetchPolicy() async {
    data = await Provider.of<AuthProvider>(context, listen: false)
        .fetchPolicy(widget.state);
    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // user = Provider.of<AuthProvider>(context).user;
    // addresses = user.address!;
    textScale = MediaQuery.of(context).textScaleFactor;
    deviceHeight = MediaQuery.of(context).size.height;
    deviceWidth = MediaQuery.of(context).size.width;

    PreferredSizeWidget? appBar = CustomAppBar(
      title: widget.state == 'TERMSANDCONDITION'
          ? 'Terms & Condition'
          : 'Privacy Policy',
      deviceWidth: deviceWidth,
      elevation: 1.0,
    );

    return Scaffold(
      backgroundColor: Theme.of(context).canvasColor,
      appBar: appBar,
      body: screenBody(),
    );
  }

  screenBody() {
    return SafeArea(
      child: isLoading
          ? Center(
              child: CircularLoader(
                  android: MediaQuery.of(context).size.width * 0.07, iOS: 12),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: deviceWidth * 0.03),
              child: Column(
                children: [
                  SizedBox(height: deviceWidth * 0.05),
                  Html(
                    data: data['content'],
                  ),
                  SizedBox(height: deviceWidth * 0.05),
                ],
              ),
            ),
    );
  }
}
