import 'package:flutter/material.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../authModule/providers/authProvider.dart';
import 'custom_appbar.dart';

class ScreenLayout extends StatefulWidget {
  const ScreenLayout({Key? key}) : super(key: key);

  @override
  _ScreenLayoutState createState() => _ScreenLayoutState();
}

class _ScreenLayoutState extends State<ScreenLayout> {
  double dH = 0.0;
  double dW = 0.0;
  double textScale = 0.0;

  Map language = {};

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    textScale = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    PreferredSizeWidget? appBar = CustomAppBar(
      title: 'Title',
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
