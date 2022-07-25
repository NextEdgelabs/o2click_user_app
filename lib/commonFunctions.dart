import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_file/open_file.dart';
import 'dart:io' show Platform;

import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

import 'main.dart';

ImagePicker _picker = new ImagePicker();

getTimePeriod(double time) {
  if (time > 12) {
    return 'pm';
  } else {
    return 'am';
  }
}

bool isSameDay(DateTime date1, DateTime date2) =>
    date1.day == date2.day &&
    date1.month == date2.month &&
    date1.year == date2.year;

Map sortMap(Map map) {
  Map sortedMap = {};
  var gg = map.keys.toList()
    ..sort((a, b) =>
        num.parse(a.split('-')[0]).compareTo(num.parse(b.split('-')[0])));

  LinkedHashMap lSMap =
      new LinkedHashMap.fromIterable(gg, key: (k) => k, value: (k) => map[k]);
  sortedMap = lSMap;
  return sortedMap;
}

showSnackbar(String msg, Color color, [int duration = 2]) {
  ScaffoldMessenger.of(navigatorKey.currentContext!).hideCurrentSnackBar();
  ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(SnackBar(
    content: Padding(
      padding: EdgeInsets.symmetric(vertical: 3),
      child: Text(msg, softWrap: true),
    ),
    behavior: SnackBarBehavior.floating,
    backgroundColor: color,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    duration: Duration(seconds: duration),
    margin: EdgeInsets.only(
      // bottom: MediaQuery.of(context).size.height * 0.77,
      bottom: 40,
      right: 20,
      left: 20,
    ),
  ));
}

pickImage(
  ImageSource source,
) async {
  ImagePicker _picker = new ImagePicker();
  final image = await _picker.pickImage(source: source);
  if (image != null) {
    return image;
  }
}

pickVideo(
  ImageSource source,
) async {
  ImagePicker _picker = new ImagePicker();
  final video = await _picker.pickVideo(source: source);
  if (video != null) {
    return video;
  }
}

Future<String> imgFromCamera() async {
  final image = await _picker.pickImage(source: ImageSource.camera);

  if (image != null) {
    return image.path;
  } else {
    return '';
  }
}

Future<String> imgFromGallery() async {
  final image = await _picker.pickImage(source: ImageSource.gallery);

  if (image != null) {
    return image.path;
  } else {
    return '';
  }
}

String getInitials(String inputString) {
  String toReturn = '';
  final List<String> sep = inputString.split(' ');
  for (String s in sep) {
    if (toReturn.length < 2) {
      toReturn += s != '' ? s[0] : '';
    }
  }
  return toReturn;
}

// navigateTo(LatLng coords) async {
//   var uri;
//   if (Platform.isIOS) {
//     uri = Uri.parse(
//         'comgooglemaps://?saddr=&daddr=${coords.latitude},${coords.longitude}&directionsmode=driving');
//   } else {
//     uri = Uri.parse(
//         "google.navigation:q=${coords.latitude},${coords.longitude}&mode=d");
//   }
//   // if (await canLaunch(uri.toString())) {
//   await launch(uri.toString());
//   // } else {
//   //   throw 'Could not launch ${uri.toString()}';
//   // }
// }

void callLaunch(mobileNumber) async {
  // if (await canLaunch(command)) {
  await launch('tel:$mobileNumber');
  // } else {
  //   print('could not launch $command');
  // }
}

openDocument(String url) async {
  if (await canLaunch(url))
    await launch(url);
  else
    showSnackbar('Could not open file', Colors.red);
}

openLocalDocument(String path) {
  try {
    OpenFile.open(path);
  } catch (e) {
    print(e);
    showSnackbar('Unable to view', Colors.red);
  }
}

hideKeyBoard(BuildContext context) =>
    FocusScope.of(context).requestFocus(FocusNode());
