import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_html_to_pdf/flutter_html_to_pdf.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:o2click/common_widgets.dart';
import 'package:open_file_safe/open_file_safe.dart';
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
  final WorkOrder workOrder;
  InvoiceScreen({required this.workOrder});

  @override
  State<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  double dH = 0.0;
  double dW = 0.0;
  double tS = 0.0;
  bool isLoading = false;
  String? pdfPath;

  num expressExtra = 0;
  num gstAmount = 0;

  generatePdf({
    required String companyAddress,
    required WorkOrder order,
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
            font-size: 17px
        }

        .top-margin {
            margin-top: 2px;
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
                        <img height="120" width="120" style="margin-right: 10px; "
                            src="https://admin.o2click.in/assets/logo/logo.png" alt=""
                            srcset="">

                    </div>
                    <p class="center" ,
                        style="margin-top: 5px; margin-bottom: 6px; font-weight: 500; font-size: 25px;">
                        Invoice
                    </p>
                    <hr color="#D3D3D3" size="1.0rem" style="margin-top: 60px; margin-bottom: 18px">

                    <div class="row spaceBetween">
                        <p class="normal-text top-margin">
                            Company Name:
                        </p>
                        <div style="width: 65%;  text-align: left;">
                            <h3 class="top-margin" style="font-size: 17px">
                                O2 clicks PVT LTD
                            </h3>
                        </div>
                    </div>

                    <div class="row spaceBetween">
                        <p class="normal-text top-margin">
                            Service ID:
                        </p>
                        <div style="width: 65%;  text-align: left;">
                            <h3 class="top-margin" style="font-size: 17px">
                               ${order.id}
                            </h3>
                        </div>
                    </div>

              

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Service Name:
                    </p>
                    <div style="width: 65%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 17px">
                            ${order.service.name} Service
                        </h3>
                    </div>

                </div>

               

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Service Placed On:
                    </p>
                    <div style="width: 65%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 17px">
                            ${DateFormat('dd MMM, yyyy').format(order.createdAt)}
                        </h3>
                    </div>
                </div>

               

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Company Address:
                    </p>
                    <div style="width: 65%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 17px">
                            $companyAddress
                        </h3>
                    </div>
                </div>

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Customer Name:
                    </p>
                    <div style="width: 65%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 17px">
                            ${Provider.of<AuthProvider>(context, listen: false).user.fullName}
                        </h3>
                    </div>
                </div>

                <div class="row spaceBetween">
                    <p class="normal-text top-margin">
                        Customer Address:
                    </p>

                    <div style="width: 65%;  text-align: left;">
                        <h3 class="top-margin" style="font-size: 17px">
                            ${getFullAddress(Provider.of<AuthProvider>(context, listen: false).user.addresses[0])}
                        </h3>
                    </div>
                </div>

                <div>
                    <div class="row spaceBetween" style="background-color: #EEEEEE; margin-top: 10px;">
                        <div>
                            <p style="margin-top:10px;margin-bottom:10px; margin-left: 15px; font-size: 22px;">
                                Particulars
                            </p>
                        </div>
                        <div>

                            <p style="margin-top:10px;margin-bottom:10px; margin-right: 15px; font-size: 22px;">
                                Price
                            </p>
                        </div>
                    </div>
                    <div class="row spaceBetween">
                        <p 
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 10px;">
                            Service Charges:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 10px;">
                            <span style="margin-right: 8px;">&#8377;</span>  ${order.price['normal'].toStringAsFixed(2)}
                        </p>
                    </div>""";

    if (order.isUrgent && order.conversionTotalAmount == null) {
      invoiceHtmlCode = invoiceHtmlCode +
          """ <div class="row spaceBetween">
                        <p 
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 10px;">
                            Express Charges:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 10px;">
                            <span style="margin-right: 8px;">&#8377;</span>  ${(expressExtra).toStringAsFixed(2)}
                        </p>
                    </div>""";
    }

    invoiceHtmlCode = invoiceHtmlCode +
        """<hr color="#D3D3D3" size="1rem" style="margin-top: 8px;">
                    <div class="row spaceBetween">
                        <p 
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 5px;">
                            Item Total:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 5px;">
                            <span style="margin-right: 8px;">&#8377;</span> ${(expressExtra + order.price['normal']).toStringAsFixed(2)}
                        </p>
                    </div>
                    <div class="row spaceBetween">
                        <p 
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 12px;">
                            SGST:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 12px;">
                            <span style="margin-right: 8px;">&#8377;</span> ${gstAmount.toStringAsFixed(2)}
                        </p>
                    </div>
                    <div class="row spaceBetween">
                        <p 
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 12px;">
                            CGST:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 12px;">
                            <span style="margin-right: 8px;">&#8377;</span> ${gstAmount.toStringAsFixed(2)}
                        </p>
                    </div>
                    <div class="row spaceBetween">
                        <p  
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 12px;">
                            Total Charges:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 12px;">
                            <span style= "margin-right: 8px;">&#8377; </span> ${order.totalAmount.toStringAsFixed(2)}
                        </p>
                    </div>
                    <hr color="#D3D3D3" size="1.0rem" style="margin-top: 8px; margin-bottom: 13px;">
                    <div class="row spaceBetween" style="background-color: #EEEEEE;">
                        <div>
                            <p
                                style= "margin-top:10px; margin-bottom:10px; margin-left: 15px; color: #FA7C59; font-weight: 600; font-size: 21px;">
                                Total Value:
                            </p>
                        </div>
                        <div>

                            <p
                                style= "margin-top:10px;margin-bottom:10px;margin-right: 15px; color: #FA7C59; font-weight: 600; font-size: 21px;">
                                <span style= "margin-right: 8px; color: #FA7C59;">&#8377; </span> ${order.totalAmount.toStringAsFixed(2)}
                            </p>
                        </div>
                    </div>
                </div>

                <div style="margin-top: 12px;">
                    <div class="row">
                        <p style="font-weight: 700; font-size: 17px;">
                            Amount ( in words ) : ${ConvertNumberToText().convert('en-in', (order.totalAmount).round())} Rupees Only</p>
                    </div>

                    """;

    if (order.conversionTotalAmount != null) {
      invoiceHtmlCode = invoiceHtmlCode +
          """
                        <p 
                            style="color: #10B981; font-size: 25px; font-weight: 600; margin-left: 5px; margin-top: 40px;">
                            Conversion to Express
                        </p>
                    <hr color="#D3D3D3" size="1rem" style="margin-top: 10px;">
                    <div class="row spaceBetween">
                        <p 
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 5px;">
                            Express Charges:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 5px;">
                            <span style="margin-right: 8px;">&#8377;</span> ${(order.price['express'] - order.price['normal']).toStringAsFixed(2)}
                        </p>
                    </div>
                    <div class="row spaceBetween">
                        <p 
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 12px;">
                            SGST:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 12px;">
                            <span style="margin-right: 8px;">&#8377;</span> ${(order.conversionTotalAmount! - (order.price['express'] - order.price['normal'])).toStringAsFixed(2)}
                        </p>
                    </div>
                    <div class="row spaceBetween">
                        <p 
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 12px;">
                            CGST:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 12px;">
                            <span style="margin-right: 8px;">&#8377;</span> ${(order.conversionTotalAmount! - (order.price['express'] - order.price['normal'])).toStringAsFixed(2)}
                        </p>
                    </div>
                    <div class="row spaceBetween">
                        <p  
                            style="font-size: 19px; font-weight: 600; margin-left: 10px; margin-top: 12px;">
                            Total Charges:
                        </p>

                        <p 
                            style="font-size: 19px; font-weight: 600;margin-right: 10px; margin-top: 12px;">
                            <span style= "margin-right: 8px;">&#8377; </span> ${order.conversionTotalAmount!.toStringAsFixed(2)}
                        </p>
                    </div>
                    <hr color="#D3D3D3" size="1.0rem" style="margin-top: 8px; margin-bottom: 13px;">
                    <div class="row spaceBetween" style="background-color: #EEEEEE;">
                        <div>
                            <p
                                style= "margin-top:10px; margin-bottom:10px; margin-left: 15px; color: #FA7C59; font-weight: 600; font-size: 21px;">
                                Total Value:
                            </p>
                        </div>
                        <div>

                            <p
                                style= "margin-top:10px;margin-bottom:10px;margin-right: 15px; color: #FA7C59; font-weight: 600; font-size: 21px;">
                                <span style= "margin-right: 8px; color: #FA7C59;">&#8377; </span> ${order.conversionTotalAmount!.toStringAsFixed(2)}
                            </p>
                        </div>
                    </div>
                </div>

                <div style="margin-top: 12px;">
                    <div class="row">
                        <p style="font-weight: 700; font-size: 17px;">
                            Amount ( in words ) : ${ConvertNumberToText().convert('en-in', (order.conversionTotalAmount!).round())} Rupees Only</p>
                    </div>

                    """;
    }

    if (order.conversionTotalAmount == null) {
      invoiceHtmlCode = invoiceHtmlCode +
          """<div class="row">
                        <p style="font-weight: 400; font-size: 15px; margin-top: 8px;">
                            Amount INR ${(order.totalAmount).toStringAsFixed(2)} settled through digital mode/payment received on placing service request
                            ID: ${order.id}</p>
                    </div>""";
    }

    invoiceHtmlCode = invoiceHtmlCode +
        """
                </div>
            </div>
        </div>
    </div>
</body>

</html>""";

    Directory? appDocDir = await getApplicationDocumentsDirectory();
    var targetPath = appDocDir.path;
    var targetFileName = "Invoice_${widget.workOrder.id}";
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

  init() async {
    if (widget.workOrder.isUrgent &&
        widget.workOrder.conversionTotalAmount == null) {
      expressExtra =
          widget.workOrder.price['express'] - widget.workOrder.price['normal'];
    }

    gstAmount = ((widget.workOrder.totalAmount -
            (expressExtra + widget.workOrder.price['normal'])) /
        2);

    generatePdf(
      order: widget.workOrder,
      companyAddress:
          "619/F,WARD VALNAI VASAHAT, COLONY MARVE ROAD, MALAD WEST, Mumbai, Maharashtra, 400064, India",
    );
  }

  @override
  void initState() {
    super.initState();

    init();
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
                      onTap: () => openLocalDocument(context, pdfPath!),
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
