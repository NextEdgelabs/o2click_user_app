import 'dart:io' show Platform;
import 'package:flutter/material.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:image_cropper/image_cropper.dart';

Widget getProfilePic(
    {required BuildContext context,
    required String? name,
    required String? avatar,
    required double radius,
    Color? backgroundColor,
    double fontSize = 18,
    FontWeight? fontWeight,
    Color? fontColor,
    required double tS}) {
  return Container(
    width: radius,
    height: radius,
    alignment: Alignment.center,
    decoration: BoxDecoration(
        shape: BoxShape.circle,
        color:
            backgroundColor ?? Theme.of(context).primaryColor.withOpacity(0.2)),
    child: avatar == null || avatar == ''
        ? Text(name != null ? getInitials(name) : '',
            style: Theme.of(context).textTheme.headline5!.copyWith(
                fontSize: tS * fontSize,
                fontWeight: fontWeight != null ? fontWeight : FontWeight.w600,
                color: fontColor != null
                    ? fontColor
                    : Theme.of(context).primaryColor))
        : Container(
            width: radius,
            height: radius,
            decoration: BoxDecoration(shape: BoxShape.circle),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(500),
              child: Image.network(
                avatar,
                fit: BoxFit.cover,
              ),
            ),
          ),
  );
}

AppBar customAppBar(
        {required BuildContext context,
        required String text,
        bool darkTheme = false}) =>
    AppBar(
      elevation: 0.2,
      title: Text(text,
          style: Theme.of(context).textTheme.headline2!.copyWith(
                color: darkTheme ? Colors.white : Colors.black,
                fontWeight: FontWeight.w600,
                fontSize: MediaQuery.of(context).textScaleFactor * 17,
              )),
      backgroundColor: darkTheme ? Colors.black : Colors.white,
      foregroundColor: darkTheme ? Colors.white : Colors.black,
    );

switchTiles(
    {required BuildContext context,
    required double dW,
    required String switchName,
    required bool switchBool,
    required Function(bool) toggleFunction}) {
  return Container(
    padding: EdgeInsets.symmetric(
      horizontal: dW * 0.04,
      vertical: dW * 0.04,
    ),
    decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              offset: Offset(0, 2),
              spreadRadius: 0,
              blurRadius: 3,
              color: Colors.black12)
        ],
        borderRadius: BorderRadius.all(Radius.circular(8))),
    height: dW * 0.15,
    child: Row(
      children: [
        Text(
          switchName,
          style: Theme.of(context)
              .textTheme
              .headline3!
              .copyWith(fontWeight: FontWeight.w500, color: Color(0xff3E3E3E)),
        ),
        Spacer(),
        FlutterSwitch(
            // borderRadius: 10,
            // activeIcon: CircleAvatar(radius: dW * 0.12),
            inactiveColor: Color(0xffBABABA),
            padding: 1,
            activeColor: Color(0xff3b82f6),
            // toggleSize: 10,
            width: dW * 0.105,
            height: dW * 0.0625,
            value: switchBool,
            onToggle: (value) {
              toggleFunction(value);
            }),
        // SizedBox(
        //   width: dW * 0.08,
        //   height: dW * 0.05,
        //   child: FittedBox(
        //     fit: BoxFit.fill,
        //     child: Switch(
        //         activeTrackColor: Color(0xff3B82F6),
        //         activeColor: Colors.white,
        //         value: serviceStatusAlert,
        //         onChanged: (value) {
        //           toggleServiceStatusAlert(value);
        //         }),
        //   ),
        // )
      ],
    ),
  );
}

playPauseButton(
    {required Color color,
    Color iconColor = Colors.white,
    required bool paused,
    double radius = 20}) {
  return Container(
    padding: EdgeInsets.all(5),
    color: Colors.transparent,
    child: Container(
      height: radius,
      width: radius,
      alignment: Alignment.center,
      padding: EdgeInsets.all(radius * 0.1),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
      child: paused
          ? FittedBox(child: Icon(Icons.play_arrow, color: iconColor))
          : FittedBox(child: Icon(Icons.pause, color: iconColor)),
    ),
  );
}

Future<String?> cropImage(String imgPath) async {
  CroppedFile? croppedFile = await ImageCropper.platform.cropImage(
    sourcePath: imgPath,
    aspectRatioPresets: Platform.isAndroid
        ? [
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio3x2,
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio16x9
          ]
        : [
            CropAspectRatioPreset.original,
            CropAspectRatioPreset.square,
            CropAspectRatioPreset.ratio3x2,
            CropAspectRatioPreset.ratio4x3,
            CropAspectRatioPreset.ratio5x3,
            CropAspectRatioPreset.ratio5x4,
            CropAspectRatioPreset.ratio7x5,
            CropAspectRatioPreset.ratio16x9
          ],
  );
  if (croppedFile != null) {
    return croppedFile.path;
  } else {
    return null;
  }
}
