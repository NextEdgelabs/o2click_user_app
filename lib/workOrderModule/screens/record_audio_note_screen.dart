import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/fontSizes.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/workOrderModule/widgets/audio_note_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:record_mp3/record_mp3.dart';

import '../../commonFunctions.dart';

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
  Map language = {};

// For player
  Duration currentPos = Duration.zero;
  Duration playerDuration = Duration.zero;
  final player = AudioPlayer();
  bool isPlaying = false;
  bool isPaused = false;
  bool isInitializingPlayer = false;

// For recorder
  String? recordedAudio;
  int totalDuration = 0;
  String statusText = '';
  String? recordFilePath;
  bool isRecordingStarted = false;
  int recordDuration = 0;
  Timer? _timer;

  void startTimer() {
    _timer = Timer.periodic(
      Duration(seconds: 1),
      (Timer timer) {
        setState(() {
          recordDuration++;
          seconds++;
        });
      },
    );
  }

  int seconds = 0;
  int minutes = 0;

  getAudioDurationText() {
    minutes = (recordDuration / 60).floor();
    if (seconds >= 60) seconds = 0;
    return '${minutes < 10 ? '0$minutes' : minutes} : ${seconds < 10 ? '0$seconds' : seconds}';
  }

  Future<bool> checkPermission() async {
    if (!await Permission.microphone.isGranted) {
      PermissionStatus status = await Permission.microphone.request();
      if (status != PermissionStatus.granted) {
        return false;
      }
    }
    return true;
  }

  // For recorder

  void startRecord() async {
    bool hasPermission = await checkPermission();
    if (hasPermission) {
      statusText = "Recording...";
      recordFilePath = await getFilePath();
      isRecordingStarted = true;
      RecordMp3.instance.start(recordFilePath!, (type) {
        statusText = "Record error--->$type";
        setState(() {});
      });
      recordDuration = 0;
      seconds = 0;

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
      isRecordingStarted = false;
      _timer!.cancel();
      _timer = null;
      recordedAudio = recordFilePath;
      currentPos = Duration.zero;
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

  resetAudio() {
    statusText = '';
    recordDuration = 0;
    seconds = 0;
    recordedAudio = null;
    pop(context);
    setState(() {});
  }

  confirmAudio() {
    pop(context);
    if (recordedAudio != null) {
      dataPop(context, recordedAudio!);
    } else {
      pop(context);
    }
  }

  // For player

  seekToDuration(double d) async // v is between 0.0 and 2000 (milliseconds)
  {
    await player.seek(Duration(milliseconds: d.toInt()));
  }

  play() async {
    try {
      final bytes = File(recordedAudio!).readAsBytesSync();
      await player.play(BytesSource(bytes));
      setState(() {});
    } catch (e) {
      print(e);
      showSnackbar('Failed to play audio note', Colors.red);
    }
  }

  pausePlayer() async {
    await player.pause();
    setState(() {});
  }

  resumePlayer() async {
    await player.resume();
    setState(() {});
  }

  initAudioPlayer() {
    player.onPlayerStateChanged.listen((state) {
      setState(() {
        isPlaying = state == PlayerState.playing;
        isPaused = state == PlayerState.paused;
      });
    });

    player.onDurationChanged.listen((newDuration) {
      setState(() {
        playerDuration = newDuration;
      });
    });

    player.onPositionChanged.listen((newPos) {
      setState(() {
        currentPos = newPos;
      });
    });

    player.onPlayerComplete.listen((event) {
      setState(() {
        isPlaying = false;
        currentPos = Duration.zero;
      });
    });
  }

  releasePlayer() async {
    await player.release();
  }

  timerContainer() {
    return Container(
      width: dW * 0.5,
      height: dW * 0.5,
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
      child: Text(getAudioDurationText(),
          style: Theme.of(context).textTheme.headline2!.copyWith(
                color: Colors.blue,
                fontWeight: FontWeight.w500,
                fontSize: tS * headline22,
              )),
    );
  }

  startStopIcon({bool showStop = false}) {
    return GestureDetector(
      onTap: () {
        if (!isPlaying) {
          if (showStop)
            stopRecord();
          else
            startRecord();
        }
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
                    color: isPlaying ? Colors.red.withOpacity(0.2) : Colors.red,
                    shape: BoxShape.circle,
                  ),
                )),
    );
  }

  audioPlayerWidget() {
    return Container(
      constraints: BoxConstraints(minHeight: dW * 0.15),
      margin: EdgeInsets.only(bottom: dW * 0.04),
      padding: EdgeInsets.symmetric(vertical: dW * 0.02, horizontal: dW * 0.03),
      width: dW,
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(width: 1, color: Colors.grey.withOpacity(0.12)),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                offset: Offset(0, 6),
                color: Colors.grey.withOpacity(0.25),
                spreadRadius: 2,
                blurRadius: 5)
          ]),
      child: Slider(
        value: currentPos.inMilliseconds.toDouble(),
        onChanged: seekToDuration,
        max: playerDuration.inMilliseconds.toDouble(),
      ),
    );
  }

  showCustomDialogBox() {
    Platform.isIOS
        ? showCupertinoDialog(
            barrierDismissible: true,
            context: context,
            builder: (context) => CupertinoAlertDialog(
              content: Text(language['recordAudioDialogContent'],
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 15,
                      )),
              actions: <Widget>[
                CupertinoDialogAction(
                  child: Text(
                    (language['cancel'] as String).toUpperCase(),
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * 14,
                        ),
                  ),
                  onPressed: () => pop(context),
                ),
                CupertinoDialogAction(
                  child: Text(
                    (language['discard'] as String).toUpperCase(),
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * 14,
                        ),
                  ),
                  onPressed: () => () {
                    resetAudio();
                  },
                ),
                CupertinoDialogAction(
                  child: Text(
                    (language['addAudio'] as String).toUpperCase(),
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * 14,
                        ),
                  ),
                  onPressed: () => () {
                    confirmAudio();
                  },
                ),
              ],
            ),
          )
        : showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              content: Text('Are you sure you want to add this audio note?',
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 15,
                      )),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () => pop(context),
                      child: Text(
                        'CANCEL',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * 14,
                            ),
                      ),
                    ),
                    Container(
                        height: 20,
                        width: 1,
                        color: Colors.black.withOpacity(0.1)),
                    TextButton(
                      onPressed: () => resetAudio(),
                      child: Text(
                        'DISCARD',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * 14,
                            ),
                      ),
                    ),
                    Container(
                        height: 20,
                        width: 1,
                        color: Colors.black.withOpacity(0.1)),
                    TextButton(
                      onPressed: () {
                        confirmAudio();
                      },
                      child: Text(
                        'YES, ADD',
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * 14,
                            ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          );
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initAudioPlayer();
  }

  @override
  void dispose() {
    super.dispose();
    if (_timer != null) _timer!.cancel();
    releasePlayer();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
        backgroundColor: Colors.white,
        appBar:
            customAppBar(context: context, text: language['recordAudioNote']),
        body: Container(
          width: dW,
          padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: dW * 0.25),
              timerContainer(),
              Spacer(),
              if (recordedAudio != null) audioPlayerWidget(),
              SizedBox(height: dW * 0.06),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (recordedAudio != null)
                    isRecordingStarted
                        ? Padding(
                            padding: EdgeInsets.all(5),
                            child: SvgPicture.asset(
                                'assets/svgIcons/play_icon.svg',
                                height: dW * 0.06,
                                color: Colors.black.withOpacity(0.2)),
                          )
                        : GestureDetector(
                            onTap: () => isPlaying
                                ? pausePlayer()
                                : isPaused
                                    ? resumePlayer()
                                    : play(),
                            child: Container(
                              padding: EdgeInsets.all(5),
                              color: Colors.transparent,
                              child: SvgPicture.asset(
                                  isPlaying
                                      ? 'assets/svgIcons/pause_icon.svg'
                                      : 'assets/svgIcons/play_icon.svg',
                                  height: dW * 0.06,
                                  color: Colors.black),
                            ),
                          ),
                  !isRecordingStarted
                      ? startStopIcon()
                      : startStopIcon(showStop: true),
                  if (recordedAudio != null)
                    GestureDetector(
                      onTap: () {
                        if (!isRecordingStarted) showCustomDialogBox();
                      },
                      child: Container(
                        padding: EdgeInsets.all(5),
                        color: Colors.transparent,
                        child: SvgPicture.asset(
                            'assets/svgIcons/add_square_icon.svg',
                            height: dW * 0.06,
                            color: isRecordingStarted
                                ? Colors.black.withOpacity(0.2)
                                : Colors.black),
                      ),
                    ),
                ],
              ),
              SizedBox(height: dW * 0.08),
            ],
          ),
        ));
  }
}
