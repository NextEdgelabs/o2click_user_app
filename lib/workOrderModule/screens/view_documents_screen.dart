import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/workOrderModule/widgets/audio_note_widget.dart';
import 'package:open_file_safe/open_file_safe.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';

class ViewDocumentsScreen extends StatefulWidget {
  ViewDocumentsScreen({required this.args});
  final ViewDocumentsScreenArguments args;

  @override
  State<ViewDocumentsScreen> createState() => _ViewDocumentsScreenState();
}

class _ViewDocumentsScreenState extends State<ViewDocumentsScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isDownloading = false;
  Map language = {};

  removeAudioNote(Map audio) {
    setState(() {
      widget.args.documents
          .removeWhere((element) => element['name'] == audio['name']);
    });
  }

  Future openFile({required String url, String? fileName}) async {
    setState(() {
      isDownloading = true;
    });
    final file = await downloadFile(url, fileName!);
    if (file == null) {
      showSnackbar('Unable to view', Colors.red);
      return;
    }
    print('Path: ${file.path}');
    try {
      final a = await OpenFile.open(file.path);
      print(a.message);
    } catch (e) {
      print(e);
      showSnackbar('Unable to view', Colors.red);
      return;
    }
    setState(() {
      isDownloading = false;
    });
  }

  customDocTile(Map doc) {
    return GestureDetector(
      onTap: () {
        if (widget.args.isLocal)
          openLocalDocument(context, doc['fileUrl']);
        else
          openFile(url: doc['fileUrl'], fileName: doc['name']);
      },
      child: Container(
        constraints: BoxConstraints(minHeight: dW * 0.15),
        margin: EdgeInsets.only(bottom: dW * 0.04),
        padding:
            EdgeInsets.symmetric(vertical: dW * 0.02, horizontal: dW * 0.03),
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
          Padding(
            padding: EdgeInsets.only(bottom: 3.0),
            child: SvgPicture.asset('assets/svgIcons/document_icon_thin.svg'),
          ),
          Column(
            children: [
              Container(
                padding: EdgeInsets.only(left: dW * 0.03),
                width: dW * 0.7,
                child: Text('${doc['name']}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                          fontSize: tS * 14,
                        )),
              ),
              if (doc['date'] != null)
                Container(
                  padding: EdgeInsets.only(
                    top: dW * 0.01,
                    left: dW * 0.03,
                  ),
                  width: dW * 0.7,
                  child: Text(
                      DateFormat('dd-MM-yyyy')
                          .format(DateTime.parse(doc['date']).toLocal()),
                      style: Theme.of(context).textTheme.headline2!.copyWith(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w400,
                            fontSize: tS * 12,
                          )),
                ),
            ],
          ),
          if (widget.args.isLocal)
            Padding(
              padding: EdgeInsets.only(bottom: 3.0),
              child: GestureDetector(
                onTap: () {
                  widget.args.documents
                      .removeWhere((element) => element['name'] == doc['name']);
                  setState(() {});
                },
                child: SvgPicture.asset(
                  'assets/svgIcons/remove.svg',
                  color: Colors.red.shade800,
                ),
              ),
            ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
      appBar: AppBar(
        elevation: 0.2,
        title: Text(
            widget.args.type == 'audio'
                ? language['viewAudioNotes']
                : language['viewDocuments'],
            style: Theme.of(context).textTheme.headline2!.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: tS * 17,
                )),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
        physics: BouncingScrollPhysics(),
        child: Column(children: [
          SizedBox(height: dW * 0.06),
          if (widget.args.type == 'audio')
            ...widget.args.documents
                .map((doc) => AudioNoteWidget(
                      audioNote: doc,
                      deleteAudioNote:
                          widget.args.isLocal ? removeAudioNote : null,
                    ))
                .toList(),
          if (widget.args.type != 'audio')
            ...widget.args.documents.map((doc) => customDocTile(doc)).toList(),
          SizedBox(height: dW * 0.03),
        ]),
      ),
    );
  }
}
