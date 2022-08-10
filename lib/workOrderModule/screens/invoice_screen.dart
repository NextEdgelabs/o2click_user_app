import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_html_to_pdf/flutter_html_to_pdf.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/common_widgets.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf_viewer_flutter/pdf_viewer_flutter.dart';
import 'package:provider/provider.dart';

import '../../authModule/model/userModel.dart';
import '../../authModule/providers/authProvider.dart';
import '../../commonFunctions.dart';
import '../../commonWidgets/ConvertNumberToText.dart';
import '../../commonWidgets/circular_loader.dart';
import '../models/work_order_model.dart';

class InvoiceScreen extends StatefulWidget {
  InvoiceScreen({required this.workOrder});
  final WorkOrder workOrder;

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isLoading = false;
  String? pdfPath;

  generatePdf({
    required String serviceId,
    required String serviceName,
    required String serviceDescription,
    required DateTime servicePlacedDate,
    required DateTime serviceDueDate,
    required String companyAddress,
    required String customerName,
    required String customerAddress,
    required num serviceAmount,
    required num taxAmount,
  }) async {
    String invoiceHtmlCode = """<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Invoice</title>

    <style>
        @import url('https://fonts.googleapis.com/css2?family=Poppins:wght@400&display=swap');

        p {
            margin: 0;
        }

        @page {
            size: A4;
            margin: 0mm 0mm 0mm 0mm;
            padding: 0mm 0mm 0mm 0mm;
        }


        body {
            font-family: 'Poppins', sans-serif;
            margin: 0;
            padding: 0;
            height: 1000px;
        }

        .container {
            margin-left: 1.5rem;
            margin-right: 1.5rem;

        }

        .row {
            display: flex;
        }

        .center {
            display: flex;
            justify-content: center;
        }

        .side-bar {
            background-color: #00a2ed;
            height: 1000px;
            width: 3.5rem;

        }


        .right-side-body {
            margin: 1.5rem;
            width: 100%;
        }

        .title-style {

            letter-spacing: 0.2rem;
            font-weight: bold;
        }

        .normal-text {
            margin: 0;
            padding: 0;
            font-weight: 100;
            font-size: 30px
        }

        .top-margin {
            margin-top: 15px;
        }

        .spaceBetween {
            justify-content: space-between;
        }

        table {
            border-collapse: collapse;
        }

        tr:nth-child(3) {
            border: solid thin;
        }

        td {
            color: black;
            text-align: center;
        }
    </style>
</head>

<body>


    <div class="">
        <div class="row">
            <div class="right-side-body">

                <div class="header">


                    <div class="center">
                        <img height="260" width="260" style="margin-right: 10px; "
                            src="https://img.freepik.com/free-vector/logo-template-background_1390-55.jpg" alt=""
                            srcset="">

                    </div>
                    <p class="center" ,
                        style="margin-top: 10px; margin-bottom: 35px; font-weight: 500; font-size: 30px;">
                        Invoice
                    </p>
                    <hr color="gray" size="1.0rem" style="margin-top: 45px; margin-bottom: 30px">

                    <div class="row spaceBetween">
                        <p class="normal-text top-margin">
                            Company Name:
                        </p>
                        <div style="width: 55%;  text-align: left;">
                            <h3 class="top-margin" style="font-size: 30px">
                                O2 clicks PVT LTD
                            </h3>
                        </div>
                    </div>

                    <div class="row spaceBetween">
                        <p class="normal-text top-margin">
                            Service ID:
                        </p>
                        <div style="width: 55%;  text-align: left;">
                            <h3 class="top-margin" style="font-size: 30px">
                               $serviceId
                            </h3>
                        </div>
                    </div>

                <div class="row">
                    <div>
                        <h4 style="margin-top:35px; margin-bottom: 25px; font-size: 30px">
                            Service Summary
                        </h4>
                    </div>
                </div>

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Service Name:
                    </p>
                    <div style="width: 55%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 30px">
                            $serviceName Service
                        </h3>
                    </div>

                </div>

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Service Description:
                    </p>
                    <div style="width: 55%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 30px">
                            $serviceDescription
                        </h3>
                    </div>
                </div>

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Service Placed On:
                    </p>
                    <div style="width: 55%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 30px">
                            ${DateFormat('dd MMM, yyyy').format(servicePlacedDate)}
                        </h3>
                    </div>
                </div>

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Service Due Date:
                    </p>
                    <div style="width: 55%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 30px">
                             ${DateFormat('dd MMM, yyyy').format(serviceDueDate)}
                        </h3>
                    </div>
                </div>

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Company Address:
                    </p>
                    <div style="width: 55%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 30px">
                            $companyAddress
                        </h3>
                    </div>
                </div>

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Customer Name:
                    </p>
                    <div style="width: 55%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 30px">
                            $customerName
                        </h3>
                    </div>
                </div>

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Customer Address:
                    </p>

                    <div style="width: 55%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 30px">
                            $customerAddress
                        </h3>
                    </div>
                </div>

                <div>
                    <div class="row spaceBetween" style="background-color: #EEEEEE; margin-top: 30px;">
                        <div>
                            <p class="normal-text" style="margin-top:20px;margin-bottom:20px; margin-left: 15px;">
                                Particulars
                            </p>
                        </div>
                        <div>

                            <p class="normal-text" style="margin-top:20px;margin-bottom:20px; margin-right: 15px;">
                                Price
                            </p>
                        </div>
                    </div>
                    <div class="row spaceBetween">
                        <p class="normal-text font-weight: 500;" ,
                            style="font-size: 25px; font-weight: 600; margin-left: 10px; margin-top: 35px;">
                            $serviceName Service:
                        </p>

                        <p class="normal-text font-weight: 500;" ,
                            style="font-size: 25px; font-weight: 600;margin-right: 10px; margin-top: 35px;">
                            &#8377; ${serviceAmount.toStringAsFixed(2)}
                        </p>
                    </div>
                    <hr color="gray" size="1.0rem" style="margin-top: 35px;">
                    <div class="row spaceBetween">
                        <p class="normal-text font-weight: 500;" ,
                            style="font-size: 25px; font-weight: 600; margin-left: 10px; margin-top: 35px;">
                            Item Total:
                        </p>

                        <p class="normal-text font-weight: 500;" ,
                            style="font-size: 25px; font-weight: 600;margin-right: 10px; margin-top: 35px;">
                            &#8377; ${serviceAmount.toStringAsFixed(2)}
                        </p>
                    </div>
                    <div class="row spaceBetween font-weight: 500;">
                        <p class="normal-text font-weight: 500;" ,
                            style="font-size: 25px; font-weight: 600; margin-left: 10px;margin-top: 45px;">
                            Taxes:
                        </p>

                        <p class="normal-text font-weight: 500;" ,
                            style="font-size: 25px; font-weight: 600;margin-right: 10px;margin-top: 45px;">
                            &#8377; ${taxAmount.toStringAsFixed(2)}
                        </p>
                    </div>
                    <div class="row spaceBetween font-weight: 500;">
                        <p  font-weight: 500;" ,
                            style="font-size: 25px; font-weight: 600; margin-left: 10px;margin-top: 45px;">
                            Total Charges:
                        </p>

                        <p class="normal-text font-weight: 500;" ,
                            style="font-size: 25px; font-weight: 600;margin-right: 10px;margin-top: 45px; ">
                            &#8377; ${(serviceAmount + taxAmount).toStringAsFixed(2)}
                        </p>
                    </div>
                    <hr color="gray" size="1.0rem" style="margin-top: 35px; margin-bottom: 27px;">
                    <div class="row spaceBetween" style="background-color: #EEEEEE;">
                        <div>
                            <p
                                style="margin-top:20px;margin-bottom:20px; margin-left: 15px; color: #FA7C59; font-weight: 600; font-size: 25px;">
                                Total Value:
                            </p>
                        </div>
                        <div>

                            <p
                                style="margin-top:20px;margin-bottom:20px;margin-right: 15px; color: #FA7C59; font-weight: 600; font-size: 25px;">
                                &#8377; ${(serviceAmount + taxAmount).toStringAsFixed(2)}
                            </p>
                        </div>
                    </div>
                </div>

                <div style="margin-top: 35px;">
                    <div class="row">
                        <p style="font-weight: 700; font-size: 28px;">
                            Amount ( in words ) : ${ConvertNumberToText().convert('en-in', (serviceAmount + taxAmount).round())} Rupees Only</p>
                    </div>
                    <div class="row">
                        <p style="font-weight: 400; font-size: 25px; margin-top: 35px;">
                            Amount INR ${(serviceAmount + taxAmount).toStringAsFixed(2)} settled through digital mode/payment received upon service completion
                            against
                            Service
                            ID: $serviceId</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>

</html>""";

    Directory? appDocDir = await getApplicationDocumentsDirectory();
    var targetPath = appDocDir.path;
    var targetFileName = "Invoice";
    var generatedPdfFile = await FlutterHtmlToPdf.convertFromHtmlContent(
        invoiceHtmlCode, targetPath, targetFileName);
    var generatedPdfFilePath = generatedPdfFile.path;
    print(generatedPdfFilePath);
    pdfPath = generatedPdfFilePath;
    setState(() {});
  }

  String getFullAddress(Address addressModel) {
    String address = '';
    if (addressModel.residence != null)
      address += addressModel.residence! + ', ';
    if (addressModel.area != null) address += addressModel.area! + ', ';
    address += addressModel.city + ', ';
    address += addressModel.state + ', ';
    address += addressModel.pincode;
    if (addressModel.landmark != null) address += ', ' + addressModel.landmark!;
    return address;
  }

  initData() async {
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    String currentAddress =
        getFullAddress(user.addresses.firstWhere((a) => a.isDefault));
    num serviceAmount = widget.workOrder.isUrgent
        ? widget.workOrder.service.price['express']
        : widget.workOrder.service.price['normal'];

    generatePdf(
        serviceId: widget.workOrder.service.id
            .substring(widget.workOrder.service.id.length - 10),
        serviceName: widget.workOrder.service.name,
        serviceDescription: widget.workOrder.service.description,
        servicePlacedDate: widget.workOrder.createdAt,
        serviceDueDate: widget.workOrder.dueDate,
        companyAddress: "Lalit Apartment, aster tower, thane 400051",
        customerName: user.fullName,
        customerAddress: currentAddress,
        serviceAmount: serviceAmount.toDouble(),
        taxAmount:
            widget.workOrder.amount.toDouble() - serviceAmount.toDouble());
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initData();
  }

  @override
  Widget build(BuildContext context) {
    dH = MediaQuery.of(context).size.height;
    dW = MediaQuery.of(context).size.width;
    tS = MediaQuery.of(context).textScaleFactor;
    return pdfPath != null
        ? PDFViewerScaffold(
            appBar: AppBar(
              elevation: 0.2,
              title: Text('Invoice',
                  style: Theme.of(context).textTheme.headline2!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                        fontSize: tS * 17,
                      )),
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              actions: [
                Padding(
                  padding: EdgeInsets.only(right: dW * 0.04),
                  child: GestureDetector(
                      onTap: () {
                        openLocalDocument(pdfPath!);
                      },
                      child: Container(
                        padding: EdgeInsets.all(5),
                        child: SvgPicture.asset(
                            'assets/svgIcons/download_invoice_icon.svg'),
                      )),
                )
              ],
            ),
            path: pdfPath,
          )
        : Scaffold(
            backgroundColor: Colors.white,
            appBar: customAppBar(context: context, text: 'Invoice'),
            body: Container(
                width: dW,
                height: dH,
                child: Center(
                  child: CircularLoader(android: dW * 0.07, iOS: dW * 0.03),
                )),
          );
  }
}
