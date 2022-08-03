import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/fontSizes.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/workOrderModule/widgets/audio_note_widget.dart';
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
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  String? recordedAudio;
  int totalDuration = 0;
  String statusText = '';
  String? recordFilePath;
  bool isStarted = false;
  int recordDuration = 0;
  Timer? _timer;

  void startTimer() {
    _timer = Timer.periodic(
      Duration(milliseconds: 1),
      (Timer timer) {
        setState(() {
          recordDuration++;
          milliseconds++;
        });
      },
    );
  }

  int seconds = 0;
  int minutes = 0;
  int milliseconds = 0;

  getAudioDurationText() {
    seconds = (recordDuration / 1000).floor();
    minutes = (seconds / 60).floor();
    if (seconds >= 60) seconds = 0;
    if (milliseconds >= 1000) milliseconds = 0;
    return '${minutes < 10 ? '0$minutes' : minutes} : ${seconds < 10 ? '0$seconds' : seconds} : ${milliseconds < 10 ? '0$milliseconds' : milliseconds}';
  }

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
      startTimer();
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
      _timer!.cancel();
      _timer = null;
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

  timerContainer() {
    return Container(
      width: dW * 0.6,
      height: dW * 0.6,
      alignment: Alignment.center,
      decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                offset: Offset(0, 6),
                color: Colors.grey.withOpacity(0.25),
                spreadRadius: 2,
                blurRadius: 5)
          ]),
      child: Text(getAudioDurationText()),
    );
  }

  startStopIcon({bool showStop = false}) {
    return GestureDetector(
      onTap: () {
        if (showStop)
          stopRecord();
        else
          startRecord();
      },
      child: Container(
          width: dW * 0.17,
          height: dW * 0.17,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    offset: Offset(0, 6),
                    color: Colors.grey.withOpacity(0.25),
                    spreadRadius: 2,
                    blurRadius: 5)
              ]),
          child: showStop
              ? Container(
                  width: dW * 0.06,
                  height: dW * 0.06,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(5)),
                )
              : Container(
                  width: dW * 0.12,
                  height: dW * 0.12,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                )),
    );
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    if (_timer != null) _timer!.cancel();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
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
                timerContainer(),
                !isStarted
                    ? Padding(
                        padding: EdgeInsets.only(top: dW * 0.06),
                        child: startStopIcon(),
                      )
                    : Padding(
                        padding: EdgeInsets.only(top: dW * 0.06),
                        child: startStopIcon(showStop: true),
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
                            recordDuration = 0;
                            milliseconds = 0;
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
