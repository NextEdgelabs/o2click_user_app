import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:o2click/chatModule/models/content_model.dart';
import 'package:o2click/chatModule/widgets/message_box.dart';
import 'package:o2click/commonWidgets/bottom_sheet_holder.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/common_widgets.dart';
import 'package:o2click/navigation/navigators.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:record_mp3/record_mp3.dart';
import 'package:video_compress/video_compress.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../fontSizes.dart';
import '../../servicesModule/models/service_request_model.dart';
import '../models/creator_model.dart';
import '../models/message_model.dart';
import '../providers/chat_provider.dart';

class ChatScreen extends StatefulWidget {
  ChatScreen({required this.serviceRequest});
  final ServiceRequest serviceRequest;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  double dW = 0.0;
  double dH = 0.0;
  double tS = 0.0;
  late Timer longPullTimer;
  final chatController = new TextEditingController();
  ScrollController _scrollController = new ScrollController();
  final chatFocusNode = new FocusNode();
  bool isSending = false;
  bool isFetching = false;
  String? pickedImage;
  String? pickedVideo;
  String? recordedAudio;
  Map? pickedDoc;
  File? thumbnail;
  List<Message> messages = [];
  bool isLazyLoading = false;
  bool isAudioSelected = false;
  int totalDuration = 0;
  String statusText = '';
  String? recordFilePath;
  bool isStarted = false;
  Timer? _timer;
  int recordDuration = 0;

  getAudioDurationText(int seconds) {
    int minutes = (seconds / 60).floor();
    return '${minutes < 10 ? '0$minutes' : minutes} : ${seconds < 10 ? '0$seconds' : seconds}';
  }

  void startTimer() {
    _timer = Timer.periodic(
      Duration(seconds: 1),
      (Timer timer) {
        setState(() {
          recordDuration++;
        });
      },
    );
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

  void startRecord() async {
    bool hasPermission = await checkPermission();
    if (hasPermission) {
      statusText = "Recording...";
      recordFilePath = await getFilePath();

      RecordMp3.instance.start(recordFilePath!, (type) {
        statusText = "Record error--->$type";
        setState(() {});
      });
      isStarted = true;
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

  void stopRecord({bool send = false}) {
    bool s = RecordMp3.instance.stop();
    _timer!.cancel();
    _timer = null;
    if (send) {
      if (s) {
        statusText = "Record complete";
        isStarted = false;
        recordedAudio = recordFilePath;
        isAudioSelected = false;
        setState(() {});
      }
      createNewMessage();
    } else {
      recordedAudio = null;
      statusText = "Record complete";
      isStarted = false;
      isAudioSelected = false;
    }
    recordDuration = 0;
    setState(() {});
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
    return sdPath + "/new_voice_note.mp3";
  }

  scrollDown() => Future.delayed(Duration(milliseconds: 100), () {
        _scrollController.animateTo(_scrollController.position.maxScrollExtent,
            duration: Duration(milliseconds: 100), curve: Curves.easeIn);
      });

  audioNoteTextField() {
    return Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.blue.shade100),
        margin: EdgeInsets.only(
            bottom: dW *
                (Platform.isIOS &&
                        dH > 890 &&
                        MediaQuery.of(context).viewInsets.bottom == 0
                    ? 0.045
                    : 0.01)),
        padding: EdgeInsets.only(
            top: dW * 0.025,
            bottom: dW * 0.025,
            left: dW * 0.03,
            right: dW * 0.03),
        width: dW * 0.92,
        child: Row(
          children: [
            GestureDetector(
              onTap: () => stopRecord(),
              child: SvgPicture.asset('assets/svgIcons/trashbin_icon.svg',
                  height: dW * 0.08),
            ),
            Spacer(),
            Text(getAudioDurationText(recordDuration),
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.black.withOpacity(0.6),
                      fontWeight: FontWeight.w400,
                      fontSize: tS * headline12,
                    )),
            GestureDetector(
              onTap: () => stopRecord(send: true),
              child: Container(
                padding: EdgeInsets.all(5),
                color: Colors.transparent,
                child: SvgPicture.asset(
                    'assets/svgIcons/upload_audio_note_icon.svg',
                    height: dW * 0.06),
              ),
            ),
          ],
        ));
  }

  chatTextField() {
    return Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.blue.shade100),
        margin: EdgeInsets.only(
            bottom: dW *
                (Platform.isIOS &&
                        dH > 890 &&
                        MediaQuery.of(context).viewInsets.bottom == 0
                    ? 0.045
                    : 0.01)),
        padding: EdgeInsets.only(
            bottom: dW * 0.01, left: dW * 0.03, right: dW * 0.03),
        width: dW * 0.92,
        child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Container(
                  width: dW * 0.92,
                  constraints: BoxConstraints(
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
                    cursorColor: Theme.of(context).primaryColor,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText: 'Type here...',
                      hintStyle:
                          TextStyle(color: Colors.black.withOpacity(0.4)),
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
                      // filled: true,
                      // fillColor: Colors.grey.shade400,
                      // suffixIcon:
                    ),
                    style: TextStyle(color: Colors.black),
                  ),
                ),
              ),
              SizedBox(width: dW * 0.01),
              Padding(
                padding: EdgeInsets.only(bottom: dW * 0.02, left: dW * 0.02),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        pickDocument();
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
                        color: Colors.black.withOpacity(0.6),
                        height: dW * 0.06,
                        fit: BoxFit.scaleDown,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: dW * 0.03),
                      child: GestureDetector(
                        onTap: () {
                          showImageOrVideoBottomSheet();
                        },
                        child: SvgPicture.asset(
                          'assets/svgIcons/gallery_icon.svg',
                          color: Colors.black.withOpacity(0.6),
                          fit: BoxFit.scaleDown,
                          height: dW * 0.06,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(right: dW * 0.03),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            isAudioSelected = true;
                          });
                          startRecord();
                        },
                        child: SvgPicture.asset(
                          'assets/svgIcons/chat_audio_icon.svg',
                          color: Colors.black.withOpacity(0.6),
                          fit: BoxFit.scaleDown,
                          height: dW * 0.06,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        createNewMessage();
                      },
                      child: SvgPicture.asset(
                        'assets/svgIcons/send_message_icon.svg',
                        color: Colors.black.withOpacity(0.6),
                        fit: BoxFit.scaleDown,
                        height: dW * 0.06,
                      ),
                    ),
                  ],
                ),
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

  showImageOrVideoBottomSheet() {
    showModalBottomSheet(
        context: context,
        elevation: 2.0,
        isScrollControlled: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
        ),
        builder: (builder) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BottomSheetHolder(),
                ListTile(
                  onTap: () {
                    pop(context);
                    pickImageToUpload();
                  },
                  title: Text('Upload Image'),
                  leading: Icon(
                    Icons.photo_camera,
                    color: Theme.of(context).primaryColor,
                    size: dW * 0.06,
                  ),
                ),
                ListTile(
                    onTap: () {
                      pop(context);
                      pickVideoToUpload();
                    },
                    title: Text('Upload Video'),
                    leading: Icon(Icons.videocam,
                        color: Theme.of(context).primaryColor,
                        size: dW * 0.06)),
              ],
            ));
  }

  Future pickDocument() async {
    late PlatformFile selectedFile;
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowMultiple: true,
      allowedExtensions: [
        'pdf',
        'png',
        'jpg',
        'jpeg',
        'doc',
        'docx',
      ],
    );
    if (result != null) {
      result.files.forEach((file) async {
        setState(() {
          selectedFile = file;
        });
        var mediaPath = Uri.decodeComponent(selectedFile.path!);
        // if (selectedFile.extension == 'pdf') {
        //   try {
        //     PdfDocument doc = await PdfDocument.openFile(mediaPath);
        //   } catch (e) {
        //     showSnackbar(
        //         "Sorry, Cannot upload protected documents", Colors.red);
        //   }
        // }
        pickedDoc = {"docName": selectedFile.name, "fileUrl": mediaPath};
        createNewMessage();
        setState(() {});
      });
    } else {
      // User canceled the picker
    }
  }

  pickImageToUpload() async {
    final img = await pickImage(ImageSource.gallery);
    if (img != null) {
      pickedImage = img!.path;

      createNewMessage();
    }
    setState(() {});
  }

  pickVideoToUpload() async {
    final vid = await pickVideo(ImageSource.gallery);
    if (vid != null) {
      pickedVideo = vid!.path;
      createNewMessage();
    }
    setState(() {});
  }

  createNewMessage() async {
    if (pickedImage == null &&
        pickedVideo == null &&
        pickedDoc == null &&
        recordedAudio == null &&
        chatController.text.trim().isEmpty) return;

    setState(() {
      isSending = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;

    Map<String, String> messageBody = {
      "customer": user.id,
      "chatRoom": widget.serviceRequest.chatRoomId,
      "content": json.encode({
        "type": pickedImage != null
            ? "Image"
            : pickedVideo != null
                ? "Video"
                : pickedDoc != null
                    ? "Document"
                    : recordedAudio != null
                        ? 'Audio'
                        : "Text",
        if (pickedDoc != null) "docName": pickedDoc!['docName'],
        if (chatController.text.trim().isNotEmpty)
          "text": chatController.text.trim()
      })
    };

    Map<String, String> files = {
      if (pickedImage != null ||
          pickedVideo != null ||
          pickedDoc != null ||
          recordedAudio != null)
        "url": pickedImage != null
            ? pickedImage
            : pickedVideo != null
                ? pickedVideo
                : recordedAudio != null
                    ? recordedAudio
                    : pickedDoc!['fileUrl']
    };

    String uniqueKey = UniqueKey().toString();
    if (pickedVideo != null) {
      thumbnail = await VideoCompress.getFileThumbnail(pickedVideo!,
          quality: 100, // default(100)
          position: -1 // default(-1)
          );
      if (thumbnail != null) {
        files["thumbnail"] = thumbnail!.path;
      }
    }

    // Add message in the UI
    final message = Message(
        id: uniqueKey,
        creator: Creator(
            id: user.id,
            fullName: user.fullName,
            phone: user.phone,
            avatar: user.avatar,
            userRole: user.userRole),
        isLocal: true,
        chatRoom: widget.serviceRequest.chatRoomId,
        content: Content(
            type: pickedImage != null
                ? "Image"
                : pickedVideo != null
                    ? "Video"
                    : pickedDoc != null
                        ? "Document"
                        : recordedAudio != null
                            ? 'Audio'
                            : "Text",
            url: pickedImage != null
                ? pickedImage
                : pickedVideo != null
                    ? pickedVideo
                    : pickedDoc != null
                        ? pickedDoc!['fileUrl']
                        : recordedAudio != null
                            ? recordedAudio
                            : '',
            docName: pickedDoc != null ? pickedDoc!['docName'] : '',
            text: chatController.text.trim().isNotEmpty
                ? chatController.text.trim()
                : '',
            thumbnail: thumbnail != null ? thumbnail!.path : ''),
        createdAt: DateTime.now());

    Provider.of<ChatProvider>(context, listen: false).addMessagse(message);
    pickedDoc = null;
    pickedImage = null;
    pickedVideo = null;
    recordedAudio = null;
    chatController.clear();
    isAudioSelected = false;
    recordedAudio = null;
    hideKeyBoard(context);
    scrollDown();

    final response = await Provider.of<ChatProvider>(context, listen: false)
        .createNewMessage(
            messageBody: messageBody,
            files: files,
            messageId: uniqueKey,
            accessToken: user.accessToken);
    if (response['success']) {
    } else {
      showSnackbar(response['message'], Colors.red);
    }

    setState(() {
      isSending = false;
    });
  }

  fetchMessages() async {
    setState(() {
      isFetching = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    Map<String, String> messageBody = {
      "chatRoomId": widget.serviceRequest.chatRoomId,
    };
    final response = await Provider.of<ChatProvider>(context, listen: false)
        .fetchMessages(
            messageBody: messageBody,
            accessToken: user.accessToken,
            isInitialFetch: true);
    if (response['success']) {
    } else {
      showSnackbar(response['message'], Colors.red);
    }
    longPull();
    scrollDown();
    setState(() {
      isFetching = false;
    });
  }

  bool _handleScrollNotification(ScrollEndNotification notification) {
    if (notification.metrics.pixels == 0) {
      lazyLoad();
    }
    return false;
  }

  lazyLoad() async {
    if (_scrollController.position.extentBefore == 0) {
      setState(() {
        isLazyLoading = true;
      });
      final user = Provider.of<AuthProvider>(context, listen: false).user;

      final messageBody = {"chatRoomId": widget.serviceRequest.chatRoomId};

      final success = await Provider.of<ChatProvider>(context, listen: false)
          .fetchMessages(
              messageBody: messageBody, accessToken: user.accessToken);

      setState(() {
        isLazyLoading = false;
      });
    }
  }

  longPull() {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    final messageBody = {
      "chatRoomId": widget.serviceRequest.chatRoomId,
      "longPulling": json.encode(true)
    };
    longPullTimer = Timer(const Duration(seconds: 5), () async {
      final response = await Provider.of<ChatProvider>(context, listen: false)
          .fetchMessages(
              messageBody: messageBody,
              accessToken: user.accessToken,
              isLongPulling: true);
      if (_scrollController.position.atEdge) {
        bool isTop = _scrollController.position.pixels == 0;
        if (!isTop) {
          scrollDown();
        }
      }
      longPull();
    });
  }

  _scrollListener() {
    if (_scrollController.position.userScrollDirection ==
            ScrollDirection.forward &&
        _scrollController.offset > dH * 0.3) {
      hideKeyBoard(context);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchMessages();
    _scrollController = ScrollController()..addListener(_scrollListener);
    Future.delayed(Duration(milliseconds: 0), () {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    longPullTimer.cancel();
    RecordMp3.instance.stop();
    if (_timer != null) _timer!.cancel();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    messages = Provider.of<ChatProvider>(context).messages;
    return Scaffold(
      appBar: customAppBar(context: context, text: 'Chat Support'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
              child: isFetching
                  ? Center(
                      child: Container(
                        child:
                            CircularLoader(android: dW * 0.07, iOS: dW * 0.03),
                      ),
                    )
                  : Stack(
                      alignment: AlignmentDirectional.topCenter,
                      children: [
                        SizedBox(
                            height: dH,
                            width: dW,
                            child: NotificationListener<ScrollEndNotification>(
                              onNotification: _handleScrollNotification,
                              child: SingleChildScrollView(
                                  physics: BouncingScrollPhysics(
                                      parent: AlwaysScrollableScrollPhysics()),
                                  controller: _scrollController,
                                  child: Column(
                                    children: [
                                      SizedBox(height: dW * 0.03),
                                      ...messages
                                          .map(
                                              (msg) => MessageBox(message: msg))
                                          .toList()
                                    ],
                                  )),
                            )),
                        if (isLazyLoading)
                          CircularLoader(android: dW * 0.05, iOS: dW * 0.015)
                      ],
                    )),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              isAudioSelected ? audioNoteTextField() : chatTextField()
            ],
          )
        ],
      ),
    );
  }
}
