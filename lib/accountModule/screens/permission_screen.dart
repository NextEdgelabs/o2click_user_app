import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/foundation/key.dart';
import 'package:flutter/src/widgets/framework.dart';
import 'package:o2click/common_widgets.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({Key? key}) : super(key: key);

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool cameraPermission = false;
  bool locationPermission = false;
  bool microphonePermission = false;
  bool storagePermission = false;

  toggleCamera(bool status) async {
    if (status) {
      await Permission.camera.request();
    } else {
      await Permission.camera.request().isDenied;
    }

    setState(() {
      cameraPermission = status;
    });
  }

  toggleLocation(bool status) {
    setState(() {
      locationPermission = status;
    });
  }

  toggleMicrophone(bool status) {
    setState(() {
      microphonePermission = status;
    });
  }

  toggleStorage(bool status) {
    setState(() {
      storagePermission = status;
    });
  }

  spaceSizeBox() => SizedBox(
        height: dW * 0.04,
      );

  init() async {
    await Permission.location.request();
    var status = await Permission.location.status;

    status.isGranted
        ? print('Permission Granted')
        : await Permission.location.request();

    setState(() {
      locationPermission = status.isGranted ? true : false;
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    init();
    super.initState();
  }

  double dW = 0;
  double dH = 0;
  @override
  Widget build(BuildContext context) {
    dW = MediaQuery.of(context).size.width;
    dH = MediaQuery.of(context).size.height;
    return Scaffold(
        appBar: customAppBar(context: context, text: 'Permissions'),
        body: Container(
          padding: EdgeInsets.all(dW * 0.04),
          child: Column(children: [
            switchTiles(
                context: context,
                dW: dW,
                switchName: 'Camera',
                switchBool: cameraPermission,
                toggleFunction: toggleCamera),
            spaceSizeBox(),
            switchTiles(
                context: context,
                dW: dW,
                switchName: 'Location',
                switchBool: locationPermission,
                toggleFunction: toggleLocation),
            spaceSizeBox(),
            switchTiles(
                context: context,
                dW: dW,
                switchName: 'Microphone',
                switchBool: microphonePermission,
                toggleFunction: toggleMicrophone),
            spaceSizeBox(),
            switchTiles(
                context: context,
                dW: dW,
                switchName: 'Storage',
                switchBool: storagePermission,
                toggleFunction: toggleStorage),
          ]),
        ));
  }
}
