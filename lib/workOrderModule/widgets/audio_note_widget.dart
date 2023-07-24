import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/common_widgets.dart';

class AudioNoteWidget extends StatefulWidget {
  final Map audioNote;
  final Function? deleteAudioNote;

  AudioNoteWidget({
    required this.audioNote,
    this.deleteAudioNote,
  });

  @override
  State<AudioNoteWidget> createState() => _AudioNoteWidgetState();
}

class _AudioNoteWidgetState extends State<AudioNoteWidget> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  Duration currentPos = Duration.zero;
  Duration duration = Duration.zero;
  final player = AudioPlayer();
  bool isPlaying = false;
  bool isPaused = false;

  // initializeAudioRecording() async {
  //   await myPlayer.openPlayer().then((value) {});
  //   _mPlayerSubscription = myPlayer.onProgress!.listen((event) {
  //     setState(() {
  //       currentPos = event.position.inMilliseconds;
  //       totalDuration = event.duration.inMilliseconds;
  //     });
  //   }, onError: (e) {
  //     print('Error Occured : $e');
  //   });
  // }

  seekToDuration(double d) async // v is between 0.0 and 2000 (milliseconds)
  {
    await player.seek(Duration(milliseconds: d.toInt()));
    currentPos = Duration(milliseconds: d.toInt());
    setState(() {});
  }

  play() async {
    print('URL : ' + widget.audioNote['fileUrl']);
    try {
      await player.play(UrlSource(widget.audioNote[
          'fileUrl'])); // "https://s3.amazonaws.com/kargopolov/kukushka.mp3"  // 'https://flutter-sound.canardoux.xyz/extract/05.mp3'
      isPaused = false;
      setState(() {});
    } catch (e) {
      print(e);
      showSnackbar('Failed to play audio note', Colors.red);
    }
  }

  pause() async {
    await player.pause();
    isPaused = true;
    setState(() {});
  }

  resume() async {
    await player.resume();
    isPaused = false;
    setState(() {});
  }

  initAudioPlayer() {
    player.onPlayerStateChanged.listen((state) {
      setState(() {
        isPlaying = state == PlayerState.playing;
      });
    });

    player.onDurationChanged.listen((newDuration) {
      setState(() {
        duration = newDuration;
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

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initAudioPlayer();
    // initializeAudioRecording();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    releasePlayer();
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${widget.audioNote['name']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 14,
                      )),
              if (widget.audioNote['date'] != null)
                Container(
                  // padding: EdgeInsets.only(top: dW * 0.007),
                  width: dW * 0.7,
                  child: Text(
                      DateFormat('dd-MM-yyyy').format(
                          DateTime.parse(widget.audioNote['date']).toLocal()),
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w400,
                            fontSize: tS * 11,
                          )),
                ),
            ],
          ),
        ),
        Expanded(
            child: Slider(
          value: currentPos.inMilliseconds.toDouble(),
          onChanged: seekToDuration,
          max: duration.inMilliseconds.toDouble(),
        )),
        GestureDetector(
          onTap: () {
            isPlaying
                ? pause()
                : isPaused
                    ? resume()
                    : play();
          },
          child: playPauseButton(
              color: Theme.of(context).primaryColor, paused: !isPlaying),
        ),
        Padding(
          padding: EdgeInsets.only(bottom: 1, left: 3),
          child: GestureDetector(
            onTap: widget.deleteAudioNote != null
                ? () => widget.deleteAudioNote!(widget.audioNote)
                : null,
            child: SvgPicture.asset(
              'assets/svgIcons/remove.svg',
              color: Colors.red.shade800,
            ),
          ),
        ),
      ]),
    );
  }
}
