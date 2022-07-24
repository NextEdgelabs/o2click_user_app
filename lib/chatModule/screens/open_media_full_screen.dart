import 'dart:io';

import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:o2click/chatModule/models/message_model.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/common_widgets.dart';
import 'package:video_player/video_player.dart';

class OpenMediaFullScreen extends StatefulWidget {
  OpenMediaFullScreen({required this.message});
  final Message message;

  @override
  State<OpenMediaFullScreen> createState() => _OpenMediaFullScreenState();
}

class _OpenMediaFullScreenState extends State<OpenMediaFullScreen> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;
  VideoPlayerController? videoPlayerController;
  ChewieController? chewieController;
  Chewie? playerWidget;

  initializeData() async {
    // if (videoPlayerController != null &&
    //     videoPlayerController.value != null &&
    //     chewieController != null) {
    //   videoPlayerController.dispose();
    //   chewieController.dispose();
    //   playerWidget = null;
    // }

    videoPlayerController = widget.message.isLocal
        ? VideoPlayerController.file(File(widget.message.content.url))
        : VideoPlayerController.network(widget.message.content.url);
    await videoPlayerController!.initialize().then((_) {
      chewieController = ChewieController(
        showOptions: false,
        showControls: false,
        videoPlayerController: videoPlayerController!,
        autoPlay: true,
        looping: true,
        allowFullScreen: false,
        deviceOrientationsAfterFullScreen: [DeviceOrientation.portraitUp],
        allowedScreenSleep: false,
        // fullScreenByDefault: true,
      );

      playerWidget = Chewie(controller: chewieController!);
      setState(() {});
    });
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if (widget.message.content.type == 'Video') initializeData();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    if (videoPlayerController != null) videoPlayerController!.dispose();
    if (chewieController != null) chewieController!.dispose();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: customAppBar(
          context: context, text: widget.message.content.type, darkTheme: true),
      body: Container(
          width: dW,
          height: dH,
          child: widget.message.content.type == 'Image'
              ? widget.message.isLocal
                  ? Image.asset(widget.message.content.url, fit: BoxFit.contain)
                  : Image.network(widget.message.content.url,
                      fit: BoxFit.contain)
              : videoPlayerController != null &&
                      chewieController != null &&
                      playerWidget != null
                  ? AspectRatio(
                      aspectRatio: videoPlayerController!.value.aspectRatio,
                      child: playerWidget!,
                    )
                  : Center(
                      child: CircularLoader(android: dW * 0.07, iOS: dW * 0.03),
                    )),
    );
  }
}
