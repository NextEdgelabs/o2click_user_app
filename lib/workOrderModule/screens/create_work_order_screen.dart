import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:o2click/commonWidgets/circular_loader.dart';
import 'package:o2click/navigation/arguments.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:provider/provider.dart';

import '../../authModule/providers/authProvider.dart';
import '../../colors.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/bottom_sheet_content.dart';
import '../../commonWidgets/raised_button.dart';
import '../../common_widgets.dart';
import '../../fontSizes.dart';
import '../../navigation/navigators.dart';
import '../../navigation/routes.dart';

class CreateWorkOrderScreen extends StatefulWidget {
  CreateWorkOrderScreen({required this.args});
  final CreateWorkOrderScreenArguments args;
  @override
  State<CreateWorkOrderScreen> createState() => _CreateWorkOrderScreenState();
}

class _CreateWorkOrderScreenState extends State<CreateWorkOrderScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  DateTime selectedDate = DateTime.now().add(Duration(days: 7));
  List<Map> selectedDocuments = [];
  List selectedAudioNotes = [];
  bool isSendingRequest = false;
  bool expandDocs = false;
  bool expandAudioNotes = false;
  String selectedDeliveryType = 'normal';
  final _formKey = GlobalKey<FormState>();
  TextEditingController queryController = new TextEditingController();
  TextEditingController instructionsController = new TextEditingController();
  TextEditingController dueDateController = new TextEditingController();
  Map language = {};

  late WorkOrderProvider workOrderProvider;

  deliveryTypeTile(
      {required String title,
      required String description,
      required String value,
      required num deliveryCharge,
      Color titleColor = Colors.black}) {
    return GestureDetector(
      onTap: () {
        if (selectedDeliveryType != value) {
          setState(() {
            selectedDeliveryType = value;
            if (selectedDeliveryType == 'express') {
              selectedDate = DateTime.now().add(Duration(hours: 24));
              dueDateController.text =
                  DateFormat('dd-MMM-yyyy').format(selectedDate);
            } else {
              setState(() {
                selectedDate = DateTime.now().add(Duration(days: 7));
                dueDateController.text =
                    DateFormat('dd-MMM-yyyy').format(selectedDate);
              });
            }
          });
        }
      },
      child: Container(
          color: Colors.transparent,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w500,
                              fontSize: tS * headline16,
                            )),
                    Padding(
                      padding: EdgeInsets.only(top: dW * 0.01),
                      child: Text(description,
                          style:
                              Theme.of(context).textTheme.headline2!.copyWith(
                                    color: Colors.black.withOpacity(0.5),
                                    fontWeight: FontWeight.w400,
                                    fontSize: tS * headline12,
                                  )),
                    )
                  ],
                ),
              ),
              Row(children: [
                Text("\u20b9 $deliveryCharge",
                    style: Theme.of(context).textTheme.headline2!.copyWith(
                          color: selectedDeliveryType == value
                              ? value == 'normal'
                                  ? Colors.black
                                  : titleColor
                              : value == 'normal'
                                  ? Colors.black.withOpacity(0.5)
                                  : titleColor,
                          fontWeight: FontWeight.w500,
                          fontSize: tS * headline14,
                        )),
                SizedBox(width: dW * 0.03),
                SvgPicture.asset(
                    selectedDeliveryType == value
                        ? 'assets/svgIcons/selected_bullet_icon.svg'
                        : 'assets/svgIcons/unselected_bullet_icon.svg',
                    height: dW * 0.06),
              ]),
            ],
          )),
    );
  }

  showCupertinoTimePicker(double width, double height) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      elevation: 1.0,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
      ),
      builder: (builder) => Theme(
        data: Theme.of(context),
        child: Container(
          height: height * 0.3,
          child: Stack(
            children: [
              CupertinoDatePicker(
                initialDateTime: DateTime.now(),
                onDateTimeChanged: (DateTime date) {
                  selectedDate = date;
                  dueDateController.text =
                      DateFormat('dd-MMM-yyyy').format(selectedDate);
                },
                minimumDate: DateTime.now(),
                maximumDate: DateTime(DateTime.now().year + 2),
                mode: CupertinoDatePickerMode.date,
              ),
              Positioned(
                right: 0,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Icon(
                    Icons.clear,
                    color: Colors.black,
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    ).then((value) {
      setState(() {});
    });
  }

  pickAudioNote() {
    push(context, NamedRoute.recordAudioNoteScreen,
            arguments: selectedAudioNotes.length + 1)
        .then((value) {
      if (value != null) {
        print(value);
        selectedAudioNotes.add({
          "name": "audio_${selectedAudioNotes.length + 1}.mp3",
          "fileUrl": value
        });
        setState(() {});
        workOrderProvider.saveWorkOrderData(
          'audioNotes',
          audioNotes: selectedAudioNotes,
          service: widget.args.service.id,
        );
      }
    });
  }

  getImage(ImageSource source) async {
    final img = await pickImage(source);
    if (img != null) {
      final response = await cropImage(img.path);
      if (response != null) {
        var mediaPath = Uri.decodeComponent(response);
        print('');
        selectedDocuments.add({
          "name":
              'image${selectedDocuments.length + 1}.${mediaPath.split('.').last}',
          "fileUrl": mediaPath
        });

        workOrderProvider.saveWorkOrderData(
          'documents',
          documents: selectedDocuments,
          service: widget.args.service.id,
        );

        setState(() {});
      }
    }
  }

  showOptionsBottomSheet() async {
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
            padding: EdgeInsets.only(left: dW * 0.08),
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
                        "Add Documents",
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
                      Padding(
                        padding: EdgeInsets.only(left: 0),
                        child: BottomSheetContent(
                          svgColor: Color.fromRGBO(175, 17, 150, 1),
                          // svgImage: "assets/svg_images/delete.svg",

                          icon: Icon(Icons.file_copy,
                              color: Theme.of(context).primaryColor),
                          title: "Files",
                          title2: "",
                          func: () {
                            pickDocument();
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: dW * 0.06),
                        child: BottomSheetContent(
                          svgColor: Color.fromRGBO(175, 17, 150, 1),
                          // svgImage: "assets/svg_images/delete.svg",

                          icon: Icon(Icons.image,
                              color: Theme.of(context).primaryColor),
                          title: "Gallery",
                          title2: "",
                          func: () {
                            getImage(ImageSource.gallery);
                            Navigator.of(context).pop();
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: dW * 0.06),
                        child: BottomSheetContent(
                          svgColor: Color.fromRGBO(1, 82, 186, 1),
                          // svgImage: "assets/svg_images/delete.svg",
                          icon: Icon(Icons.camera_alt,
                              color: Theme.of(context).primaryColor),
                          title: "Camera",
                          title2: "",
                          func: () {
                            getImage(ImageSource.camera);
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
    // pickDocument()
  }

  customAddDocumentButton(
      {required String type,
      required String svgIcon,
      required String text,
      required String viewText,
      required List selectedFiles}) {
    return GestureDetector(
      onTap: () {
        if (type == 'document') {
          if (selectedFiles.isEmpty) {
            showOptionsBottomSheet();
          } else {
            setState(() {
              expandDocs = !expandDocs;
            });
          }
        } else if (type == 'audio') {
          if (selectedFiles.isEmpty) {
            pickAudioNote();
          } else {
            setState(() {
              expandAudioNotes = !expandAudioNotes;
            });
          }
        }
      },
      child: AnimatedContainer(
        duration: Duration(milliseconds: 900),
        curve: Curves.easeInBack,
        width: dW,
        padding:
            EdgeInsets.symmetric(horizontal: dW * 0.04, vertical: dW * 0.03),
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
        child: Column(
          children: [
            Row(children: [
              SvgPicture.asset(svgIcon,
                  color: Theme.of(context).primaryColor, height: dW * 0.06),
              Text(
                  "  ${selectedFiles.isNotEmpty ? '$viewText x ${selectedFiles.length}' : text}",
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                        fontSize: tS * 14,
                      )),
              Spacer(),
              selectedFiles.isNotEmpty
                  ? type == 'document'
                      ? expandDocs
                          ? Transform.scale(
                              scaleY: -1,
                              child: SvgPicture.asset(
                                  'assets/svgIcons/arrow_downward.svg',
                                  color: Colors.black,
                                  height: dW * 0.05))
                          : SvgPicture.asset(
                              'assets/svgIcons/arrow_downward.svg',
                              color: Colors.black,
                              height: dW * 0.05)
                      : expandAudioNotes
                          ? Transform.scale(
                              scaleY: -1,
                              child: SvgPicture.asset(
                                  'assets/svgIcons/arrow_downward.svg',
                                  color: Colors.black,
                                  height: dW * 0.05))
                          : SvgPicture.asset(
                              'assets/svgIcons/arrow_downward.svg',
                              color: Colors.black,
                              height: dW * 0.05)
                  : Icon(Icons.add,
                      color: Theme.of(context).primaryColor, size: dW * 0.07)
            ]),
            if (type == 'document' && expandDocs && selectedFiles.isNotEmpty)
              Column(
                children: [
                  SizedBox(height: 10),
                  ListTile(
                    visualDensity: VisualDensity(horizontal: 0, vertical: -2),
                    dense: true,
                    contentPadding: EdgeInsets.symmetric(
                        vertical: 2, horizontal: dW * 0.02),
                    title: Text(language['viewDocuments'],
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 14,
                            )),
                    trailing:
                        SvgPicture.asset('assets/svgIcons/arrow_right.svg'),
                    onTap: () => push(context, NamedRoute.viewDocumentsScreen,
                        arguments: ViewDocumentsScreenArguments(
                            documents: selectedDocuments,
                            type: type,
                            isLocal: true)),
                  ),
                  ListTile(
                    dense: true,
                    visualDensity: VisualDensity(horizontal: 0, vertical: -4),
                    contentPadding: EdgeInsets.symmetric(
                        vertical: 2, horizontal: dW * 0.02),
                    title: Text(language['addDocuments'],
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 14,
                            )),
                    trailing:
                        SvgPicture.asset('assets/svgIcons/add_doc_icon.svg'),
                    onTap: () => showOptionsBottomSheet(),
                  )
                ],
              ),
            if (type == 'audio' && expandAudioNotes && selectedFiles.isNotEmpty)
              Column(
                children: [
                  SizedBox(height: 10),
                  ListTile(
                    visualDensity: VisualDensity(horizontal: 0, vertical: -2),
                    dense: true,
                    contentPadding: EdgeInsets.symmetric(
                        vertical: 2, horizontal: dW * 0.02),
                    title: Text(language['viewAudioNotes'],
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 14,
                            )),
                    trailing:
                        SvgPicture.asset('assets/svgIcons/arrow_right.svg'),
                    onTap: () => push(context, NamedRoute.viewDocumentsScreen,
                        arguments: ViewDocumentsScreenArguments(
                            documents: selectedAudioNotes,
                            type: type,
                            isLocal: true)),
                  ),
                  ListTile(
                    dense: true,
                    visualDensity: VisualDensity(horizontal: 0, vertical: -4),
                    contentPadding: EdgeInsets.symmetric(
                        vertical: 2, horizontal: dW * 0.02),
                    title: Text(language['addAudioNotes'],
                        style: Theme.of(context).textTheme.headline2!.copyWith(
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                              fontSize: tS * 14,
                            )),
                    trailing:
                        SvgPicture.asset('assets/svgIcons/add_doc_icon.svg'),
                    onTap: () => pickAudioNote(),
                  )
                ],
              )
          ],
        ),
      ),
    );
  }

  customTextField({
    required TextEditingController controller,
    required String hintText,
    TextInputType? textInputType,
    TextCapitalization? textCapitalization,
    required String? Function(String?)? validator,
    String? Function(String?)? onChanged,
  }) {
    return TextFormField(
      // inputFormatters: [
      //   FilteringTextInputFormatter.digitsOnly
      // ],

      style: TextStyle(fontSize: tS * headline14, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        hintStyle: Theme.of(context).textTheme.headline5!.copyWith(
            fontSize: tS * headline14,
            color: Colors.black.withOpacity(0.4),
            fontWeight: FontWeight.w500),
        contentPadding: EdgeInsets.symmetric(
          horizontal: dW * 0.034,
          vertical: dW * 0.03,
        ),
        hintText: hintText,
        counterText: "",
        fillColor: Theme.of(context).primaryColor.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
          borderRadius: BorderRadius.circular(10),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Theme.of(context).primaryColor),
        ),
      ),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      cursorColor: Colors.black,
      textCapitalization: textCapitalization != null
          ? textCapitalization
          : TextCapitalization.none,
      controller: controller,
      keyboardType:
          textInputType != null ? textInputType : TextInputType.multiline,
      maxLines: null,
      textInputAction: TextInputAction.newline,
      onChanged: onChanged,
      validator: validator,
    );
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

        final String extension = mediaPath.split('.').last.toLowerCase();
        if (extension == 'png' || extension == 'jpg' || extension == 'jpeg') {
          final response = await cropImage(mediaPath);

          if (response != null) {
            var croppedMediaPath = Uri.decodeComponent(response);
            print('');
            selectedDocuments.add({
              "name":
                  'image${selectedDocuments.length + 1}.${croppedMediaPath.split('.').last}',
              "fileUrl": croppedMediaPath
            });

            setState(() {});

            workOrderProvider.saveWorkOrderData(
              'documents',
              documents: selectedDocuments,
              service: widget.args.service.id,
            );
          }
          //
        } else {
          selectedDocuments
              .add({"name": selectedFile.name, "fileUrl": mediaPath});

          setState(() {});

          workOrderProvider.saveWorkOrderData(
            'documents',
            documents: selectedDocuments,
            service: widget.args.service.id,
          );
        }
      });
    } else {
      // User canceled the picker
    }
  }

  goToSummaryScreen() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      isSendingRequest = true;
    });
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    Map<String, String> serviceBody = {
      "query": queryController.text.trim(),
      "instructions": instructionsController.text.trim(),
      "dueDate": selectedDate.toString(),
      "service": widget.args.service.id,
      "isUrgent": json.encode(selectedDeliveryType == 'express'),
    };
    Map<String, String> files = {};
    selectedDocuments.forEach((doc) {
      files[doc['name']] = doc['fileUrl'];
    });
    selectedAudioNotes.forEach((audio) {
      files[audio['name']] = audio['fileUrl'];
    });

    if (Provider.of<AuthProvider>(context, listen: false).razorPayId == '') {
      await Provider.of<AuthProvider>(context, listen: false)
          .getAppConfig("Razorpay");
    }

    push(context, NamedRoute.workOrderSummaryScreen,
        arguments: WorkOrderSummaryScreenArguments(
            service: widget.args.service,
            body: serviceBody,
            isExpressDelivery: selectedDeliveryType == 'express',
            files: files));

    if (mounted)
      setState(() {
        isSendingRequest = false;
      });
  }

  @override
  void initState() {
    super.initState();

    workOrderProvider = Provider.of<WorkOrderProvider>(context, listen: false);
    if (workOrderProvider.savedWorkOrder.isNotEmpty &&
        workOrderProvider.savedWorkOrder['service'] == widget.args.service.id) {
      queryController.text = workOrderProvider.savedWorkOrder['query'] ?? '';
      instructionsController.text =
          workOrderProvider.savedWorkOrder['instructions'] ?? '';
      selectedDocuments = workOrderProvider.savedWorkOrder['documents'] ?? [];
      selectedAudioNotes = workOrderProvider.savedWorkOrder['audioNotes'] ?? [];
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    language = Provider.of<AuthProvider>(context).selectedLanguage;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0.2,
        title: Text(widget.args.service.name,
            style: Theme.of(context).textTheme.headline2!.copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                  fontSize: tS * 17,
                )),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
                child: SizedBox(
              child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: dW * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: dW * 0.05),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                              height: dW * 0.17,
                              width: dW * 0.31,
                              decoration: BoxDecoration(
                                  border: Border.all(
                                      width: 1,
                                      color: Theme.of(context).primaryColor),
                                  borderRadius: BorderRadius.circular(7)),
                              child: widget.args.service.imageUrl != ''
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(7),
                                      child: Image.network(
                                          widget.args.service.imageUrl,
                                          fit: BoxFit.cover),
                                    )
                                  : ClipRRect(
                                      borderRadius: BorderRadius.circular(7),
                                      child: Image.asset(
                                          'assets/placeholders/placeholder.jpg',
                                          fit: BoxFit.cover),
                                    )),
                          Padding(
                            padding: EdgeInsets.only(left: dW * 0.04),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: dW * 0.5,
                                  child: Text(
                                      '${widget.args.service.name} Service',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: true,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline2
                                          ?.copyWith(
                                            fontSize: tS * headline18,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black,
                                          )),
                                ),
                                Padding(
                                  padding: EdgeInsets.only(top: dW * 0.01),
                                  child: Text(
                                      "\u20b9 ${widget.args.service.price['normal']}",
                                      style: Theme.of(context)
                                          .textTheme
                                          .headline2
                                          ?.copyWith(
                                            fontSize: tS * headline16,
                                            fontWeight: FontWeight.w500,
                                            color:
                                                Theme.of(context).primaryColor,
                                          )),
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                      Padding(
                        padding:
                            EdgeInsets.only(bottom: dW * 0.02, top: dW * 0.05),
                        child: Text(
                            "${widget.args.service.name} ${language['details']}",
                            style:
                                Theme.of(context).textTheme.headline2?.copyWith(
                                      fontSize: tS * headline16,
                                      fontWeight: FontWeight.w500,
                                      color: Theme.of(context).primaryColor,
                                    )),
                      ),
                      Container(
                        margin: EdgeInsets.only(
                          bottom: dW * 0.01,
                          top: dW * 0.03,
                        ),
                        constraints: BoxConstraints(maxWidth: dW * 0.7),
                        child: Text(
                          language['addQuery'],
                          style: Theme.of(context)
                              .textTheme
                              .headline5!
                              .copyWith(
                                  fontSize: tS * 15,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w400),
                        ),
                      ),
                      Container(
                          child: customTextField(
                              controller: queryController,
                              textCapitalization: TextCapitalization.sentences,
                              hintText: language['addQueryHint'],
                              validator: (value) {
                                if (value!.isEmpty) {
                                  return language['queryValidation'];
                                }
                              },
                              onChanged: (String? val) {
                                workOrderProvider.saveWorkOrderData(
                                  'query',
                                  value: val,
                                  service: widget.args.service.id,
                                );

                                return null;
                              })),
                      SizedBox(height: dW * 0.08),
                      Container(
                        margin: EdgeInsets.only(bottom: dW * 0.01),
                        constraints: BoxConstraints(maxWidth: dW * 0.7),
                        child: Text(
                          language['addInstructions'],
                          style: Theme.of(context)
                              .textTheme
                              .headline5!
                              .copyWith(
                                  fontSize: tS * 15,
                                  color: Colors.black,
                                  fontWeight: FontWeight.w400),
                        ),
                      ),
                      Container(
                          child: customTextField(
                              controller: instructionsController,
                              textCapitalization: TextCapitalization.sentences,
                              hintText: language['addInstructionsHint'],
                              validator: null,
                              onChanged: (String? val) {
                                workOrderProvider.saveWorkOrderData(
                                  'instructions',
                                  value: val,
                                  service: widget.args.service.id,
                                );

                                return null;
                              })),
                      // SizedBox(height: dW * 0.08),
                      // Container(
                      //   margin: EdgeInsets.only(bottom: dW * 0.01),
                      //   constraints: BoxConstraints(maxWidth: dW * 0.7),
                      //   child: Text(
                      //     'Add Due Date',
                      //     style: Theme.of(context)
                      //         .textTheme
                      //         .headline5!
                      //         .copyWith(
                      //             fontSize: tS * 15,
                      //             color: Colors.black,
                      //             fontWeight: FontWeight.w400),
                      //   ),
                      // ),
                      // Container(
                      //   child: InkWell(
                      //     splashColor: Colors.white,
                      //     onTap: () {
                      //       Platform.isIOS
                      //           ? showCupertinoTimePicker(dW, dH)
                      //           : showDatePicker(
                      //               context: context,
                      //               firstDate:
                      //                   DateTime.now().add(Duration(days: 7)),
                      //               initialDate:
                      //                   DateTime.now().add(Duration(days: 7)),
                      //               lastDate: DateTime(DateTime.now().year + 2),
                      //               initialEntryMode:
                      //                   DatePickerEntryMode.calendarOnly,
                      //             ).then((date) {
                      //               if (date != null) {
                      //                 setState(() {
                      //                   selectedDate = date;
                      //                   dueDateController.text =
                      //                       DateFormat('dd-MMM-yyyy')
                      //                           .format(selectedDate);
                      //                 });
                      //                 hideKeyBoard(context);
                      //               }
                      //             });
                      //     },
                      //     child: IgnorePointer(
                      //       child: TextFormField(
                      //           // inputFormatters: [
                      //           //   FilteringTextInputFormatter.digitsOnly
                      //           // ],

                      //           style: TextStyle(
                      //               fontSize: tS * headline14,
                      //               fontWeight: FontWeight.w500),
                      //           decoration: InputDecoration(
                      //             hintStyle: Theme.of(context)
                      //                 .textTheme
                      //                 .headline5!
                      //                 .copyWith(
                      //                     fontSize: tS * headline14,
                      //                     color: Colors.black.withOpacity(0.4),
                      //                     fontWeight: FontWeight.w500),
                      //             contentPadding: EdgeInsets.symmetric(
                      //                 vertical: dW * 0.03,
                      //                 horizontal: dW * 0.034),
                      //             hintText: "Choose due date",
                      //             fillColor: Theme.of(context)
                      //                 .primaryColor
                      //                 .withOpacity(0.1),
                      //             border: OutlineInputBorder(
                      //               borderRadius: BorderRadius.circular(10),
                      //               borderSide: BorderSide(
                      //                   color: Theme.of(context).primaryColor),
                      //             ),
                      //             focusedBorder: OutlineInputBorder(
                      //               borderRadius: BorderRadius.circular(10),
                      //               borderSide: BorderSide(
                      //                   color: Theme.of(context).primaryColor),
                      //             ),
                      //             enabledBorder: OutlineInputBorder(
                      //               borderSide: BorderSide(
                      //                   color: Theme.of(context).primaryColor),
                      //               borderRadius: BorderRadius.circular(10),
                      //             ),
                      //             errorBorder: OutlineInputBorder(
                      //               borderRadius: BorderRadius.circular(10),
                      //               borderSide: BorderSide(
                      //                   color: Theme.of(context).primaryColor),
                      //             ),
                      //             disabledBorder: OutlineInputBorder(
                      //               borderRadius: BorderRadius.circular(10),
                      //             ),
                      //             filled: true,
                      //             focusedErrorBorder: OutlineInputBorder(
                      //               borderRadius: BorderRadius.circular(30),
                      //               borderSide:
                      //                   BorderSide(color: Colors.grey.shade300),
                      //             ),
                      //             suffixIcon: Container(
                      //               padding: EdgeInsets.all(12),
                      //               child: SvgPicture.asset(
                      //                 'assets/svgIcons/calendar_icon.svg',
                      //                 color: Theme.of(context).primaryColor,
                      //               ),
                      //             ),
                      //           ),
                      //           cursorColor: Colors.black,
                      //           textCapitalization: TextCapitalization.words,
                      //           controller: dueDateController,
                      //           keyboardType: TextInputType.text,
                      //           onChanged: (value) {
                      //             // widget.args.setExitValue();
                      //           },
                      //           validator: (value) {
                      //             if (value!.isEmpty) {
                      //               return 'Please select the due date';
                      //             }
                      //           }),
                      //     ),
                      //   ),
                      // ),
                      SizedBox(height: dW * 0.08),
                      Column(
                        children: [
                          customAddDocumentButton(
                              type: 'document',
                              svgIcon: 'assets/svgIcons/document_icon_thin.svg',
                              text: language['addDocuments'],
                              viewText: language['documents'],
                              selectedFiles: selectedDocuments),
                          SizedBox(height: dW * 0.03),
                          customAddDocumentButton(
                              type: 'audio',
                              svgIcon: 'assets/svgIcons/audio_note_icon.svg',
                              text: language['addAudioNotes'],
                              viewText: language['audioNotes'],
                              selectedFiles: selectedAudioNotes)
                        ],
                      ),
                      SizedBox(height: dW * 0.08),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(language['selectDeliveryType'],
                              style: Theme.of(context)
                                  .textTheme
                                  .headline5!
                                  .copyWith(
                                      fontSize: tS * headline15,
                                      color: Colors.black,
                                      fontWeight: FontWeight.w400)),
                          Container(
                              margin: EdgeInsets.only(top: dW * 0.035),
                              child: Text(
                                language['dueDateDisclaimer'],
                                style: Theme.of(context)
                                    .textTheme
                                    .headline1!
                                    .copyWith(
                                      fontSize: tS * 13,
                                      color: Color(0xFFACACB4),
                                      fontWeight: FontWeight.w400,
                                    ),
                              )),
                          Container(
                            margin: EdgeInsets.only(top: dW * 0.045),
                            width: dW,
                            padding: EdgeInsets.symmetric(
                                horizontal: dW * 0.04, vertical: dW * 0.05),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                    width: 1,
                                    color: Colors.grey.withOpacity(0.12)),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                      offset: Offset(0, 6),
                                      color: Colors.grey.withOpacity(0.25),
                                      spreadRadius: 2,
                                      blurRadius: 5)
                                ]),
                            child: Column(children: [
                              deliveryTypeTile(
                                  title: language['normalService'],
                                  description:
                                      language['normalServiceDescription'],
                                  deliveryCharge:
                                      widget.args.service.price['normal'],
                                  value: 'normal'),
                              SizedBox(height: dW * 0.04),
                              deliveryTypeTile(
                                  title: language['expressService'],
                                  titleColor: greenPrimary,
                                  deliveryCharge:
                                      widget.args.service.price['express'],
                                  description:
                                      language['expressServiceDescription'],
                                  value: 'express'),
                            ]),
                          ),
                        ],
                      ),
                      SizedBox(height: dW * 0.1)
                    ],
                  )),
            )),
            Padding(
              padding: EdgeInsets.symmetric(
                  vertical: dW * 0.03, horizontal: dW * 0.04),
              child: buildRaisedButton(
                dW,
                dW * 0.12,
                goToSummaryScreen,
                isSendingRequest
                    ? circularForButton(dW * 0.05)
                    : Text(
                        language['continue'],
                        style: Theme.of(context).textTheme.headline2?.copyWith(
                              fontSize: tS * 16,
                              fontWeight: FontWeight.w600,
                              letterSpacing: .50,
                              color: Colors.white,
                            ),
                      ),
                TargetPlatform.android,
                Theme.of(context).primaryColor,
                10,
              ),
            )
          ],
        ),
      ),
    );
  }
}
