import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/authModule/providers/authProvider.dart';
import 'package:o2click/chatModule/models/message_model.dart';
import 'package:o2click/colors.dart';
import 'package:o2click/commonFunctions.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:o2click/navigation/routes.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../fontSizes.dart';

class MessageBox extends StatefulWidget {
  MessageBox({required this.message});
  final Message message;

  @override
  State<MessageBox> createState() => _MessageBoxState();
}

class _MessageBoxState extends State<MessageBox> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;

  openInFullScreen() {
    push(context, NamedRoute.openMediaFullScreen, arguments: widget.message);
  }

  bool isMyMessage = false;
  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    isMyMessage =
        Provider.of<AuthProvider>(context).user.id == widget.message.creator.id;
    return Padding(
      padding:
          EdgeInsets.only(bottom: dW * 0.03, left: dW * 0.03, right: dW * 0.03),
      child: Row(
        mainAxisAlignment:
            isMyMessage ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: dW * 0.02, vertical: dW * 0.02),
            decoration: BoxDecoration(
                color: isMyMessage ? violetPrimaryColor : Colors.white,
                border: isMyMessage
                    ? null
                    : Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                    bottomLeft: isMyMessage ? Radius.circular(12) : Radius.zero,
                    bottomRight:
                        isMyMessage ? Radius.zero : Radius.circular(12))),
            constraints:
                BoxConstraints(maxWidth: dW * 0.6, minWidth: dW * 0.25),
            child: Stack(
              children: [
                Column(
                  children: [
                    if (widget.message.content.type == 'Image')
                      GestureDetector(
                        onTap: () => openInFullScreen(),
                        child: Container(
                          width: dW * 5,
                          child: widget.message.isLocal
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                      File(widget.message.content.url),
                                      fit: BoxFit.fitWidth),
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                      widget.message.content.url,
                                      fit: BoxFit.fitWidth),
                                ),
                        ),
                      ),
                    if (widget.message.content.type == 'Video')
                      GestureDetector(
                        onTap: () => openInFullScreen(),
                        child: Container(
                          width: dW * 5,
                          child: Stack(
                              alignment: AlignmentDirectional.center,
                              children: [
                                widget.message.isLocal
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.file(
                                            File(widget
                                                .message.content.thumbnail),
                                            fit: BoxFit.fitWidth),
                                      )
                                    : ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: Image.network(
                                            widget.message.content.thumbnail,
                                            fit: BoxFit.fitWidth),
                                      ),
                                Container(
                                    decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.black.withOpacity(0.3)),
                                    width: dW * 0.09,
                                    height: dW * 0.09,
                                    child: Icon(Icons.play_arrow,
                                        color: Colors.white, size: dW * 0.05))
                              ]),
                        ),
                      ),
                    if (widget.message.content.type == 'Document')
                      GestureDetector(
                        onTap: () {
                          if (widget.message.isLocal)
                            openLocalDocument(widget.message.content.url);
                          else
                            openDocument(widget.message.content.url);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              color: isMyMessage
                                  ? Colors.white
                                  : Colors.grey.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12)),
                          padding: EdgeInsets.symmetric(
                              horizontal: dW * 0.02, vertical: dW * 0.02),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                    right: dW * 0.015, top: dW * 0.007),
                                child: SvgPicture.asset(
                                    'assets/svgIcons/document_icon.svg',
                                    height: dW * 0.05),
                              ),
                              Expanded(
                                child: Container(
                                  child: Column(
                                    children: [
                                      Text(widget.message.content.docName),
                                    ],
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    if (widget.message.content.type == 'Text')
                      Text(widget.message.content.text,
                          style: Theme.of(context)
                              .textTheme
                              .headline2!
                              .copyWith(
                                color:
                                    isMyMessage ? Colors.white : Colors.black,
                                fontWeight: FontWeight.w500,
                                fontSize: tS * headline14,
                              )),
                    SizedBox(height: dW * 0.06),
                  ],
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: dW * 0.15,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                              '${DateFormat.jm().format(widget.message.createdAt)} ',
                              style: Theme.of(context)
                                  .textTheme
                                  .headline2!
                                  .copyWith(
                                    color: isMyMessage
                                        ? Colors.white
                                        : Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * 9,
                                  )),
                          if (isMyMessage)
                            SvgPicture.asset(
                              'assets/svgIcons/double_tick_icon.svg',
                              height: dW * 0.04,
                            )
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
