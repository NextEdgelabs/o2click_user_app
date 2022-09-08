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
  num totalAmount;
  num cashAmount;
  num walletAmount;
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
    required this.totalAmount,
    required this.cashAmount,
    required this.walletAmount,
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
        totalAmount: t['totalAmount'] ?? 0,
        cashAmount: t['cashAmount'] ?? 0,
        walletAmount: t['walletAmount'] ?? 0,
        currentBalance: t['currentBalance'] ?? 0,
        workOrder: t['workOrder'] ?? '',
        service:
            t['service'] != null ? Service.jsonToService(t['service']) : null,
        createdAt: DateTime.parse(t['createdAt']).toLocal(),
      );
}
