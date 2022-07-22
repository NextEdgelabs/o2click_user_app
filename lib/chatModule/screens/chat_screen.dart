import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:o2click/common_widgets.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;
  final chatController = new TextEditingController();
  final _scrollController = new ScrollController();
  final chatFocusNode = new FocusNode();

  scrollDown() => Future.delayed(Duration(milliseconds: 100), () {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: Duration(milliseconds: 100), curve: Curves.easeIn);
      });

  chatTextField() {
    return Container(
        padding: EdgeInsets.only(
            bottom: dW *
                (Platform.isIOS &&
                        dH > 890 &&
                        MediaQuery.of(context).viewInsets.bottom == 0
                    ? 0.045
                    : 0.01)),
        width: dW * 0.92,
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Container(
                  width: dW * 0.92,
                  constraints: BoxConstraints(
                    // minHeight: dW * 0.1,
                    maxHeight: dW * 0.33,
                  ),
                  child: TextFormField(
                    controller: chatController,
                    maxLines: null,
                    focusNode: chatFocusNode,

                    onTap: () {
                      // if (_scrollController.position.atEdge) {
                      //   bool isTop =
                      //       _scrollController.position.pixels == 0;
                      //   if (!isTop) {
                      Future.delayed(Duration(milliseconds: 400), scrollDown);
                      //   }
                      // }
                    },
                    // onFieldSubmitted: (_) => createMessage(),
                    cursorColor: Theme.of(context).primaryColor,
                    textInputAction: TextInputAction.newline,
                    cursorHeight: 15,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(vertical: dW * 0.03),
                      enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.transparent),
                          borderRadius: BorderRadius.all(Radius.circular(18))),
                      focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.transparent),
                          borderRadius: BorderRadius.all(Radius.circular(18))),
                      border: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.transparent),
                          borderRadius: BorderRadius.all(Radius.circular(18))),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      // suffixIcon:
                    ),
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
              SizedBox(width: dW * 0.01),
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      // openBottomSheet(true);

                      // widget.c.addMessage(Message(
                      //     content: Content(
                      //         type: 'Image', url: img!.path),
                      //     creator: creator.firstWhere((element) =>
                      //         element.id == user.clubs[0].id),
                      //     time: DateTime.now()));
                    },
                    child: SvgPicture.asset(
                      'assets/svgIcons/attach_icon.svg',
                      fit: BoxFit.scaleDown,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // openBottomSheet(true);

                      // widget.c.addMessage(Message(
                      //     content: Content(
                      //         type: 'Image', url: img!.path),
                      //     creator: creator.firstWhere((element) =>
                      //         element.id == user.clubs[0].id),
                      //     time: DateTime.now()));
                    },
                    child: SvgPicture.asset(
                      'assets/svgIcons/gallery_icon.svg',
                      fit: BoxFit.scaleDown,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      // openBottomSheet(true);

                      // widget.c.addMessage(Message(
                      //     content: Content(
                      //         type: 'Image', url: img!.path),
                      //     creator: creator.firstWhere((element) =>
                      //         element.id == user.clubs[0].id),
                      //     time: DateTime.now()));
                    },
                    child: SvgPicture.asset(
                      'assets/svgIcons/chat_audio_icon.svg',
                      fit: BoxFit.scaleDown,
                    ),
                  ),
                ],
              )
              // GestureDetector(
              //   onTap: () {},
              //   child: Container(
              //     width: dW * 0.105,
              //     height: dW * 0.11,
              //     decoration: BoxDecoration(
              //         color: Theme.of(context).primaryColor,
              //         borderRadius: BorderRadius.circular(12)),
              //     child: SvgPicture.asset(
              //       'assets/svgIcons/send.svg',
              //       fit: BoxFit.scaleDown,
              //       color: Colors.white,
              //     ),
              //   ),
              // ),
            ]));
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
      appBar: customAppBar(context: context, text: 'Chat Support'),
      body: Column(
        children: [
          Expanded(
              child: SizedBox(
                  child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        children: [],
                      )))),
          chatTextField()
        ],
      ),
    );
  }
}
