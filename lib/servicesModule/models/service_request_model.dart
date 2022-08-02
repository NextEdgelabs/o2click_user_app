import 'package:o2click/servicesModule/models/service_model.dart';

class ServiceRequest {
  final String id;
  final String query;
  final String employee;
  final String instructions;
  final List? documents;
  final List? audioNotes;
  String serviceStatus;
  final Service service;
  final DateTime dueDate;
  final num amount;
  final String invoice;
  final String chatRoomId;
  final String rzpOrderId;
  DateTime? completedOn;
  DateTime? cancelledOn;
  Map? feedback;
  final DateTime createdAt;
  final bool isUrgent;

  ServiceRequest({
    required this.id,
    required this.query,
    required this.instructions,
    this.documents,
    this.audioNotes,
    this.employee = '',
    required this.serviceStatus,
    required this.service,
    required this.dueDate,
    required this.amount,
    required this.invoice,
    required this.chatRoomId,
    required this.rzpOrderId,
    this.completedOn,
    this.cancelledOn,
    this.feedback,
    this.isUrgent = false,
    required this.createdAt,
  });

  static ServiceRequest jsonToServiceRequest(Map requestData) => ServiceRequest(
      id: requestData['_id'],
      query: requestData['query'],
      instructions: requestData['instructions'] ?? '',
      employee: requestData['employee'] ?? '',
      documents: requestData['documents'],
      audioNotes: requestData['audioNotes'],
      serviceStatus: requestData['customerServiceStatus'],
      service: Service.jsonToService(requestData['service']),
      dueDate: DateTime.parse(requestData['customerDueDate']).toLocal(),
      completedOn: requestData['completedOn'] != null
          ? DateTime.parse(requestData['completedOn']).toLocal()
          : null,
      cancelledOn: requestData['cancelledOn'] != null
          ? DateTime.parse(requestData['cancelledOn']).toLocal()
          : null,
      createdAt: DateTime.parse(requestData['createdAt']).toLocal(),
      amount: requestData['amount'],
      isUrgent: requestData['isUrgent'] ?? false,
      invoice: requestData['invoice'] ?? '',
      feedback: requestData['feedback'],
      rzpOrderId: requestData['rzpOrderId'] ?? '',
      chatRoomId: requestData['chatRoomId'] ?? '');
}
