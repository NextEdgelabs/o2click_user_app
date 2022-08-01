import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/fontSizes.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/servicesModule/widgets/audio_note_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record_mp3/record_mp3.dart';

class RecordAudioNoteScreen extends StatefulWidget {
  RecordAudioNoteScreen({required this.index});
  final int index;

  @override
  State<RecordAudioNoteScreen> createState() => _RecordAudioNoteScreenState();
}

class _RecordAudioNoteScreenState extends State<RecordAudioNoteScreen> {
  String? recordedAudio;
  int totalDuration = 0;
  String statusText = '';
  String? recordFilePath;
  bool isStarted = false;

  // initializeAudioRecording() async {
  //   PermissionStatus status = await Permission.microphone.request();
  //   if (status != PermissionStatus.granted)
  //     throw RecordingPermissionException("Microphone permission not granted");
  //   else {
  //     await myRecorder.openRecorder().then((_) {
  //       setState(() {
  //         isInitialized = true;
  //       });
  //     });

  //     mySubscription = myRecorder.onProgress!.listen((event) {
  //       totalDuration = event.duration.inSeconds;
  //       print(totalDuration);
  //       setState(() {});
  //     });
  //   }
  // }

  // startRecordingAudio() {
  //   recordedAudio = null;
  //   myRecorder
  //       .startRecorder(toFile: 'newAudio.aac', codec: Codec.aacADTS)
  //       .then((value) => setState(() {}));
  // }

  // stopRecordingAudio() async {
  //   recordedAudio = await myRecorder.stopRecorder();
  //   print('New audio note URL : ' + recordedAudio.toString());
  //   // track = Track(
  //   //     trackPath: recordedAudio, trackTitle: 'NewAudio', codec: Codec.mp3);
  //   setState(() {});
  // }

  Future<bool> checkPermission() async {
    if (!await Permission.microphone.isGranted) {
      PermissionStatus status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        return false;
      }
    }
    return true;
  }

  void startRecord() async {
    bool hasPermission = await checkPermission();
    if (hasPermission) {
      statusText = "Recording...";
      recordFilePath = await getFilePath();
      isStarted = true;
      RecordMp3.instance.start(recordFilePath!, (type) {
        statusText = "Record error--->$type";
        setState(() {});
      });
    } else {
      statusText = "No microphone permission";
    }
    setState(() {});
  }

  void pauseRecord() {
    if (RecordMp3.instance.status == RecordStatus.PAUSE) {
      bool s = RecordMp3.instance.resume();
      if (s) {
        statusText = "Recording...";
        setState(() {});
      }
    } else {
      bool s = RecordMp3.instance.pause();
      if (s) {
        statusText = "Recording pause...";
        setState(() {});
      }
    }
  }

  void stopRecord() {
    bool s = RecordMp3.instance.stop();
    if (s) {
      statusText = "Record complete";
      isStarted = false;
      recordedAudio = recordFilePath;
      setState(() {});
    }
  }

  void resumeRecord() {
    bool s = RecordMp3.instance.resume();
    if (s) {
      statusText = "Recording...";
      setState(() {});
    }
  }

  Future<String> getFilePath() async {
    Directory storageDirectory = await getApplicationDocumentsDirectory();
    String sdPath = storageDirectory.path + "/record";
    var d = Directory(sdPath);
    if (!d.existsSync()) {
      d.createSync(recursive: true);
    }
    return sdPath + "/audio_${widget.index}.mp3";
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: customAppBar(context: context, text: 'Record Audio Note'),
        body: Container(
          width: dW,
          padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (recordedAudio == null) ...[
                Text(statusText),
                !isStarted
                    ? Padding(
                        padding: EdgeInsets.only(top: dW * 0.06),
                        child: TextButton(
                            style: ButtonStyle(
                                backgroundColor: MaterialStateProperty.all(
                                    Theme.of(context).primaryColor)),
                            onPressed: () {
                              startRecord();
                            },
                            child: Text('Start Recording',
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline14,
                                    ))),
                      )
                    : Padding(
                        padding: EdgeInsets.only(top: dW * 0.06),
                        child: TextButton(
                            style: ButtonStyle(
                                backgroundColor: MaterialStateProperty.all(
                                    Theme.of(context).primaryColor)),
                            onPressed: () {
                              stopRecord();
                            },
                            child: Text('Stop',
                                style: Theme.of(context)
                                    .textTheme
                                    .headline2!
                                    .copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
                                      fontSize: tS * headline14,
                                    ))),
                      )
              ],
              if (recordedAudio != null) ...[
                AudioNoteWidget(audioNote: {
                  "name": "NewAudioNote",
                  "fileUrl": recordedAudio
                }),
                Padding(
                  padding: EdgeInsets.only(top: dW * 0.06),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                          style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.all(
                                  Theme.of(context).primaryColor)),
                          onPressed: () {
                            statusText = '';

                            recordedAudio = null;
                            setState(() {});
                          },
                          child: Text('Retake',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * headline14,
                                  ))),
                      SizedBox(width: dW * 0.1),
                      TextButton(
                          style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.all(
                                  Theme.of(context).primaryColor)),
                          onPressed: () {
                            if (recordedAudio != null) {
                              dataPop(context, recordedAudio!);
                            } else {
                              pop(context);
                            }
                          },
                          child: Text('Confirm',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                    fontSize: tS * headline14,
                                  ))),
                    ],
                  ),
                )
              ]
            ],
          ),
        ));
  }
}
