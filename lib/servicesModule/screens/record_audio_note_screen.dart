import 'dart:async';

import 'package:flutter/material.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/common_widgets.dart';
import 'package:flutter_sound_lite/flutter_sound.dart';
import 'package:flutter_sound_lite/public/flutter_sound_recorder.dart';
import 'package:o2click/fontSizes.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/servicesModule/widgets/audio_note_widget.dart';
import 'package:permission_handler/permission_handler.dart';

class RecordAudioNoteScreen extends StatefulWidget {
  const RecordAudioNoteScreen({Key? key}) : super(key: key);

  @override
  State<RecordAudioNoteScreen> createState() => _RecordAudioNoteScreenState();
}

class _RecordAudioNoteScreenState extends State<RecordAudioNoteScreen> {
  bool isInitialized = false;
  FlutterSoundRecorder myRecorder = FlutterSoundRecorder();
  late StreamSubscription mySubscription;
  String? recordedAudio;
  Track? track;
  var player;
  int totalDuration = 0;

  initializeAudioRecording() async {
    PermissionStatus status = await Permission.microphone.request();
    if (status != PermissionStatus.granted)
      throw RecordingPermissionException("Microphone permission not granted");
    else {
      await myRecorder.openAudioSession().then((_) {
        setState(() {
          isInitialized = true;
        });
      });

      mySubscription = myRecorder.onProgress!.listen((event) {
        totalDuration = event.duration.inSeconds;
        print(totalDuration);
        setState(() {});
      });
    }
  }

  startRecordingAudio() {
    recordedAudio = null;
    myRecorder
        .startRecorder(toFile: 'NewAudio.aac', codec: Codec.aacADTS)
        .then((value) => setState(() {}));
  }

  stopRecordingAudio() async {
    recordedAudio = await myRecorder.stopRecorder();
    print('New audio note URL : ' + recordedAudio.toString());
    // track = Track(
    //     trackPath: recordedAudio, trackTitle: 'NewAudio', codec: Codec.mp3);
    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initializeAudioRecording();
  }

  @override
  Widget build(BuildContext context) {
    final dH = MediaQuery.of(context).size.height;
    final dW = MediaQuery.of(context).size.width;
    final tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: customAppBar(context: context, text: 'Record Audio Note'),
        body: !isInitialized
            ? CircularLoader(android: dW * 0.07, iOS: dW * 0.03)
            : Container(
                width: dW,
                padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (recordedAudio == null) ...[
                      myRecorder.isRecording
                          ? Text('Recording started')
                          : myRecorder.isStopped
                              ? Text('Record Audio')
                              : Text('Record Audio'),
                      !myRecorder.isRecording
                          ? Padding(
                              padding: EdgeInsets.only(top: dW * 0.06),
                              child: TextButton(
                                  style: ButtonStyle(
                                      backgroundColor:
                                          MaterialStateProperty.all(
                                              Theme.of(context).primaryColor)),
                                  onPressed: () {
                                    startRecordingAudio();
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
                                      backgroundColor:
                                          MaterialStateProperty.all(
                                              Theme.of(context).primaryColor)),
                                  onPressed: () {
                                    stopRecordingAudio();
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
