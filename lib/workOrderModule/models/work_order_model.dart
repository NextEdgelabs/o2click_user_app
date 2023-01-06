import 'package:o2click/servicesModule/models/service_model.dart';

import '../../authModule/model/userModel.dart';

class WorkOrder {
  final String id;
  final String query;
  final String employee;
  final String instructions;
  final List? documents;
  final List? audioNotes;
  String serviceStatus;
  String transactionStatus;
  final Service service;
  final DateTime dueDate;
  final num totalAmount;
  final num walletAmount;
  final num cashAmount;
  final String invoice;
  final String chatRoomId;
  final List rzpOrderId;
  DateTime? completedOn;
  DateTime? refundedOn;
  Map? refundData;
  DateTime? cancelledOn;
  Map? feedback;
  final DateTime createdAt;
  final bool isUrgent;
  final FinalResponse? finalResponse;
  final Address address;
  final Map price;
  final String? convertToExpressTransactionStatus;
  final num? conversionTotalAmount;
  final num? conversionWalletAmount;
  final num? conversionCashAmount;

  WorkOrder({
    required this.id,
    required this.query,
    required this.instructions,
    this.documents,
    this.audioNotes,
    this.employee = '',
    required this.serviceStatus,
    required this.transactionStatus,
    required this.service,
    required this.dueDate,
    required this.totalAmount,
    required this.walletAmount,
    required this.cashAmount,
    required this.invoice,
    required this.chatRoomId,
    required this.rzpOrderId,
    this.completedOn,
    this.refundedOn,
    this.refundData,
    this.cancelledOn,
    this.feedback,
    this.isUrgent = false,
    required this.createdAt,
    this.finalResponse,
    required this.address,
    required this.price,
    this.convertToExpressTransactionStatus,
    this.conversionTotalAmount,
    this.conversionWalletAmount,
    this.conversionCashAmount,
  });

  static WorkOrder jsonToServiceRequest(Map requestData) => WorkOrder(
        id: requestData['_id'],
        address: Address.jsonToAddress(requestData['address']),
        price: requestData['price'],
        query: requestData['query'],
        instructions: requestData['instructions'] ?? '',
        employee: requestData['employee'] ?? '',
        documents: requestData['documents'] ?? [],
        audioNotes: requestData['audioNotes'] ?? [],
        serviceStatus: requestData['customerServiceStatus'],
        transactionStatus: requestData['transactionStatus'] ?? 'Pending',
        service: Service.jsonToService(requestData['service']),
        dueDate: DateTime.parse(requestData['customerDueDate']).toLocal(),
        completedOn: requestData['completedOn'] != null
            ? DateTime.parse(requestData['completedOn']).toLocal()
            : null,
        refundedOn: requestData['refundedOn'] != null
            ? DateTime.parse(requestData['refundedOn']).toLocal()
            : null,
        refundData: requestData['refundData'],
        cancelledOn: requestData['cancelledOn'] != null
            ? DateTime.parse(requestData['cancelledOn']).toLocal()
            : null,
        createdAt: DateTime.parse(requestData['createdAt']).toLocal(),
        totalAmount: requestData['totalAmount'] ?? 0,
        walletAmount: requestData['walletAmount'] ?? 0,
        cashAmount: requestData['cashAmount'] ?? 0,
        isUrgent: requestData['isUrgent'] ?? false,
        invoice: requestData['invoice'] ?? '',
        feedback: requestData['feedback'],
        rzpOrderId: requestData['rzpOrderId'] ?? '',
        finalResponse: requestData['finalResponse'] != null
            ? FinalResponse.jsonToFinalResponse(requestData['finalResponse'])
            : null,
        chatRoomId: requestData['chatRoomId'] ?? '',
        convertToExpressTransactionStatus:
            requestData['convertToExpressTransactionStatus'],
        conversionTotalAmount: requestData['conversionTotalAmount'],
        conversionWalletAmount: requestData['conversionWalletAmount'],
        conversionCashAmount: requestData['conversionCashAmount'],
      );
}

class FinalResponse {
  final String? text;
  final List? documents;
  final List? audioNotes;

  FinalResponse({
    required this.text,
    required this.documents,
    required this.audioNotes,
  });

  static FinalResponse jsonToFinalResponse(Map finalResponseData) =>
      FinalResponse(
          text: finalResponseData['text'],
          documents: finalResponseData['documents'],
          audioNotes: finalResponseData['audioNotes']);
}
