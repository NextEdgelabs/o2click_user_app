import 'package:o2click/servicesModule/models/service_model.dart';

class Transaction {
  String id;
  String transactionType;
  String transactionStatus;
  String transactionMedium;
  String transactionFor;
  // String rzpOrderId;
  // String rzpPaymentId;
  // String paidSuccesOn;
  num amount;
  num currentBalance;
  String? workOrder;
  Service? service;
  DateTime createdAt;

  Transaction({
    required this.id,
    required this.transactionType,
    required this.transactionStatus,
    required this.transactionMedium,
    required this.transactionFor,
    // required this.rzpOrderId,
    // required this.rzpPaymentId,
    // required this.paidSuccesOn,
    required this.amount,
    required this.currentBalance,
    required this.workOrder,
    required this.service,
    required this.createdAt,
  });

  static Transaction jsonToTransaction(t) => Transaction(
        id: t['_id'],
        transactionType: t['transactionType'],
        transactionStatus: t['transactionStatus'],
        transactionMedium: t['transactionMedium'],
        transactionFor: t['transactionFor'] ?? 'Work Order',
        amount: t['amount'] ?? 0,
        currentBalance: t['currentBalance'] ?? 0,
        workOrder: t['workOrder'] ?? '',
        service:
            t['service'] != null ? Service.jsonToService(t['service']) : null,
        createdAt: DateTime.parse(t['createdAt']).toLocal(),
      );
}
