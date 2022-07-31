import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/common_widgets.dart';

class AudioNoteWidget extends StatefulWidget {
  AudioNoteWidget({required this.audioNote});
  final Map audioNote;

  @override
  State<AudioNoteWidget> createState() => _AudioNoteWidgetState();
}

class _AudioNoteWidgetState extends State<AudioNoteWidget> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isPlaying = false;
  bool isPaused = false;
  FlutterSoundPlayer myPlayer = FlutterSoundPlayer();
  StreamSubscription? _mPlayerSubscription;
  int currentPos = 0;
  int totalDuration = 0;

  initializeAudioRecording() async {
    await myPlayer.openPlayer().then((value) {});
    _mPlayerSubscription = myPlayer.onProgress!.listen((event) {
      setState(() {
        currentPos = event.position.inMilliseconds;
        totalDuration = event.duration.inMilliseconds;
      });
    }, onError: (e) {
      print('Error Occured : $e');
    });
  }

  seekToDuration(double d) async // v is between 0.0 and 2000 (milliseconds)
  {
    await myPlayer.seekToPlayer(Duration(milliseconds: d.floor()));
    currentPos = d.floor();
    setState(() {});
  }

  play() async {
    var a = Uri.encodeComponent(widget.audioNote['fileUrl']);
    print('URI : ' + a.toString());
    try {
      await myPlayer.setSubscriptionDuration(Duration(milliseconds: 100));
      await myPlayer.startPlayer(
          fromURI: 'https://flutter-sound.canardoux.xyz/extract/05.mp3',
          codec: Codec.aacADTS,
          whenFinished: () {
            currentPos = totalDuration;
            isPlaying = false;
            setState(() {});
          });
      isPlaying = true;
      setState(() {});
    } catch (e) {
      print(e);
      showSnackbar('Failed to play audio note', Colors.red);
    }
  }

  pause() async {
    await myPlayer.pausePlayer();
    isPlaying = false;
    setState(() {});
  }

  resume() async {
    await myPlayer.resumePlayer();
    isPlaying = true;
    setState(() {});
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initializeAudioRecording();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    myPlayer.closePlayer();
    _mPlayerSubscription = null;
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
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
      child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        SvgPicture.asset('assets/svgIcons/audio_note_icon.svg'),
        Container(
          padding: EdgeInsets.only(left: dW * 0.03),
          width: dW * 0.3,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('${widget.audioNote['name']}',
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                      fontSize: tS * 14,
                    )),
          ),
        ),
        Expanded(
            child: Slider(
          value: currentPos.toDouble(),
          onChanged: seekToDuration,
          max: totalDuration.toDouble(),
        )),
        GestureDetector(
          onTap: () {
            if (myPlayer.isPaused)
              resume();
            else if (myPlayer.isPlaying)
              pause();
            else
              play();
          },
          child: playPauseButton(
              color: Theme.of(context).primaryColor, paused: !isPlaying),
        )
      ]),
    );
  }
}
