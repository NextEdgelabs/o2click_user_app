import 'dart:collection';
import 'dart:ffi';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';

import 'main.dart';
import 'transactionModule/models/transaction_model.dart';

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

String amountText(double amount) {
  String amountString = amount.toStringAsFixed(2);

  if (amountString.split('.')[1][1] == '0') {
    amountString =
        amountString.split('.')[0] + '.' + amountString.split('.')[1][0];
    if (amountString.split('.')[1][0] == '0') {
      amountString = amountString.split('.')[0];
    }
  }
  return amountString;
}

String regExpText(String text) {
  return text.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (match) => '${match[1]},');
}

String convertAmountString(double amount) {
  var strToReturn;
  String aS = amount.round().toStringAsFixed(0);
  // if (amount < 100000) {
  //   return regExpText(aS);
  // }
  final list = aS.split('.');
  aS = list[0];
  final length = aS.length;
  if (length < 6) {
    strToReturn = amountText(amount);
  } else if (length == 6) {
    String trail = aS.substring(length - 5, length);
    String lead = aS.substring(0, length - 5);
    if (trail[0] != '0') lead = lead + '.${trail[0]}';
    strToReturn = lead + 'L';
  } else if (length == 7) {
    String trail = aS.substring(length - 6, length);
    String lead = aS.substring(0, length - 6) + '0';
    if (trail[0] != '0') lead = lead + '.${trail[0]}';
    strToReturn = lead + 'L';
  } else if (length > 7) {
    String trail = aS.substring(length - 7, length);
    String lead = aS.substring(0, length - 7);
    if (trail[0] != '0') lead = lead + '.${trail[0]}';
    strToReturn = lead + 'Cr';
  }
  return strToReturn;
}

getTimeDifferenceText(Duration differnce) {
  if (differnce.inDays != 0)
    return '${differnce.inDays} ${differnce.inDays > 1 ? 'days' : 'day'}';

  if (differnce.inHours != 0) {
    return '${differnce.inHours} ${differnce.inHours > 1 ? 'hrs' : 'hr'}' +
        ' ${(differnce.inMinutes / 60).toStringAsFixed(0)} min';
  }

  if (differnce.inMinutes != 0) {
    return '${differnce.inMinutes} ${differnce.inMinutes > 1 ? 'minutes' : 'minute'}';
  }

  if (differnce.inSeconds != 0) {
    return '${differnce.inSeconds} ${differnce.inSeconds > 1 ? 'seconds' : 'second'}';
  }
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

Future<File?> downloadFile(String url, String? fileName) async {
  final appStorage = await getApplicationDocumentsDirectory();
  final file = File('${appStorage.path}/$fileName');
  //
  try {
    final response = await Dio().get(
      url,
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: false,
        receiveTimeout: 0,
      ),
    );
    //
    final raf = file.openSync(mode: FileMode.write);
    raf.writeFromSync(response.data);
    await raf.close();
    //
    return file;
  } catch (e) {
    return null;
  }
}

// openDocument(String url) async {
//   if (await canLaunch(url))
//     await launch(url);
//   else
//     showSnackbar('Could not open file', Colors.red);
// }

openLocalDocument(BuildContext context, String path) {
  try {
    OpenFile.open(path);
  } catch (e) {
    print(e);
    showSnackbar(
        Provider.of<AuthProvider>(context).selectedLanguage['unableToView'],
        Colors.red);
  }
}

hideKeyBoard(BuildContext context) =>
    FocusScope.of(context).requestFocus(FocusNode());

String getTransactionTitle(BuildContext context, Transaction transaction) {
  final language =
      Provider.of<AuthProvider>(context, listen: false).selectedLanguage;
  return transaction.transactionFor == 'Work Order'
      ? language['paidFor'] +
          ' ${transaction.service!.name} ${(language['service'] as String).toLowerCase()}'
      : transaction.transactionFor == 'Cashback'
          ? language['cashbackReceived']
          : (transaction.transactionFor == 'Refund')
              ? language['refundOf'] +
                  ' ${transaction.service!.name} ${(language['service'] as String).toLowerCase()}'
              : '';
}

getRefundValue(Map refundData) =>
    refundData['refundCash'] + refundData['refundWallet'];
