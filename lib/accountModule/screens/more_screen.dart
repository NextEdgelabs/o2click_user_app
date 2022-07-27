import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/authModule/model/userModel.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/fontSizes.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';

import '../../commonWidgets/dialog_Box.dart';
import '../../navigation/navigators.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({Key? key}) : super(key: key);

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  late UserModal user;

  customOptionTile(
      {required String svgIcon,
      required String text,
      required Function onTap,
      bool showDivider = true}) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => onTap(),
          child: Container(
            decoration: BoxDecoration(
                color: Colors.transparent,
                border: showDivider
                    ? Border(
                        bottom: BorderSide(width: 1, color: Color(0xffD9D9D9)))
                    : Border.all(style: BorderStyle.none)),
            padding: EdgeInsets.only(
                top: dW * 0.04,
                bottom: dW * 0.04,
                left: dW * 0.04,
                right: dW * 0.05),
            // margin: EdgeInsets.only(top: dW * 0.02, bottom: dW * 0.02),
            // height: dW * 0.1,
            child: Row(children: [
              SvgPicture.asset(
                svgIcon,
                height: dW * 0.063,
                width: dW * 0.063,
              ),
              SizedBox(width: dW * 0.04),
              Text(text,
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Color(0xff3E3E3E),
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 18,
                      )),
              Spacer(),
              SvgPicture.asset('assets/svgIcons/arrow_right.svg'),
            ]),
          ),
        ),
      ],
    );
  }

  showDialogueBox() async {
    customDialogBox(
      okBtnPress: () {
        logout();
        return false;
      },
      cancelBtnPress: () {
        Navigator.pop(context);
        return false;
      },
      context: context,
      contentStyle: TextStyle(fontSize: tS * 15),
      title: 'Alert!',
      titleStyle: TextStyle(fontSize: tS * 20, fontWeight: FontWeight.w500),
      content: 'Are you sure you want to logout?',
      okBtnText: 'YES, LOGOUT',
      cancelBtnText: 'NO',
      okBtnStyle: TextStyle(color: Theme.of(context).primaryColor),
      cancelBtnStyle: TextStyle(color: Colors.grey),
    );
  }

  logout() async {
    final response =
        await Provider.of<AuthProvider>(context, listen: false).logout();
    if (response) {
      pushAndRemoveUntil(context, NamedRoute.loginScreen,
          arguments: LoginScreenArguments());
    }
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    user = Provider.of<AuthProvider>(context).user;
    return Scaffold(
        body: Container(
      width: dW,
      height: dH,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(top: dW * 0.12, bottom: dW * 0.02),
              child: getProfilePic(
                  context: context,
                  radius: dW * 0.3,
                  name: user.fullName,
                  fontSize: 25,
                  avatar: user.avatar,
                  tS: tS),
            ),
            Text(user.fullName,
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                      fontSize: tS * 18,
                    )),
            SizedBox(height: dW * 0.12),
            Container(
              margin: EdgeInsets.symmetric(horizontal: dW * 0.04),
              // padding: EdgeInsets.symmetric(
              //     horizontal: dW * 0.03, vertical: dW * 0.03),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      offset: Offset(0, 2),
                      spreadRadius: 0,
                      blurRadius: 2,
                      color: Colors.black12,
                    )
                  ]),
              child: Column(
                children: [
                  customOptionTile(
                      onTap: () => push(context, NamedRoute.editProfileScreen),
                      svgIcon: 'assets/svgIcons/edit_profile_icon.svg',
                      text: 'Edit Profile'),
                  customOptionTile(
                      onTap: () =>
                          push(context, NamedRoute.serviceStatusScreen),
                      svgIcon: 'assets/svgIcons/document_icon_thin.svg',
                      text: 'Service Status'),
                  customOptionTile(
                      onTap: () =>
                          push(context, NamedRoute.selectLanguageScreen),
                      svgIcon: 'assets/svgIcons/language_icon.svg',
                      text: 'Language'),
                  customOptionTile(
                      onTap: () =>
                          push(context, NamedRoute.selectAddressScreen),
                      svgIcon: 'assets/svgIcons/location_icon.svg',
                      text: 'Manage Address'),
                  customOptionTile(
                      onTap: () => push(context, NamedRoute.settingsScreen),
                      svgIcon: 'assets/svgIcons/settings_icon.svg',
                      text: 'Settings'),
                  customOptionTile(
                      onTap: () => push(context, NamedRoute.helpScreen),
                      svgIcon: 'assets/svgIcons/help_icon.svg',
                      text: 'Help'),
                  customOptionTile(
                      onTap: () => showDialogueBox(),
                      svgIcon: 'assets/svgIcons/logout_icon.svg',
                      text: 'Logout',
                      showDivider: false),
                ],
              ),
            )
          ],
        ),
      ),
    ));
  }
}
