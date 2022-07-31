import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/servicesModule/widgets/audio_note_widget.dart';
import 'package:open_file/open_file.dart';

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

  customDocTile(Map doc) {
    return GestureDetector(
      onTap: () {
        if (widget.args.isLocal)
          openLocalDocument(doc['fileUrl']);
        else
          openDocument(doc['fileUrl']);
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
          SvgPicture.asset('assets/svgIcons/document_icon_thin.svg'),
          Container(
            padding: EdgeInsets.only(left: dW * 0.03),
            width: dW * 0.7,
            child: Text('${doc['name']}',
                style: Theme.of(context).textTheme.headline2!.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                      fontSize: tS * 14,
                    )),
          )
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return Scaffold(
      appBar: AppBar(
        elevation: 0.2,
        title: Text("View Documents",
            style: Theme.of(context).textTheme.headline2!.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: tS * 17,
                )),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
        child: Column(children: [
          SizedBox(height: dW * 0.06),
          if (widget.args.type == 'audio')
            ...widget.args.documents
                .map((doc) => AudioNoteWidget(audioNote: doc))
                .toList(),
          if (widget.args.type != 'audio')
            ...widget.args.documents.map((doc) => customDocTile(doc)).toList(),
          SizedBox(height: dW * 0.03),
        ]),
      ),
    );
  }
}
