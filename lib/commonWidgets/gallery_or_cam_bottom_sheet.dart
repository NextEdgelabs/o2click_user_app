import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:o2click/commonWidgets/bottom_sheet_content.dart';

import '../commonFunctions.dart';

void galleryOrCamBottomSheet(Function pickMedia,
    {required double width, required BuildContext context}) {
  hideKeyBoard(context);
  showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(left: width * 0.08, bottom: width * 0.1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 20, top: 20),
                    child: Text(
                      "Pick Media",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color.fromRGBO(41, 49, 49, 1),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: EdgeInsets.only(bottom: 25),
                child: Row(
                  children: [
//                       InkWell(
//                         onTap: () {},
//                         child: BottomSheetContent(
//                           svgColor: Color.fromRGBO(218, 11, 11, 1),
// // svgImage: "assets/svg_images/delete.svg",
//                           icon: Icon(Icons.delete),
//                           title: "Remove",
//                           title2: " Photo",
//                           func: () {
//                             setState(() {
//                               remove = true;
//                               pickedImage = '';
//                               userDetail.avatar = '';
//                             });
//                             Navigator.of(context).pop();
//                           },
//                         ),
//                       ),
                    Padding(
                      padding: EdgeInsets.only(left: 0),
                      child: BottomSheetContent(
                        svgColor: Color.fromRGBO(175, 17, 150, 1),
                        icon: Icon(Icons.image,
                            color: Theme.of(context).primaryColor),
                        title: "Gallery",
                        title2: "",
                        func: () {
                          pickMedia(ImageSource.gallery);
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: width * 0.06),
                      child: BottomSheetContent(
                        svgColor: Color.fromRGBO(1, 82, 186, 1),
// svgImage: "assets/svg_images/delete.svg",
                        icon: Icon(Icons.camera_alt,
                            color: Theme.of(context).primaryColor),
                        title: "Camera",
                        title2: "",
                        func: () {
                          pickMedia(ImageSource.camera);
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      });
}
