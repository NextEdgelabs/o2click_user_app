import 'package:flutter/cupertino.dart';

import '../../api.dart';
import '../../http_helper.dart';
import '../models/work_order_model.dart';

class WorkOrderProvider with ChangeNotifier {
  List<WorkOrder> _homeScreenOrders = [];
  List<WorkOrder> _pendingWorkOrders = [];
  List<WorkOrder> _completedWorkOrders = [];
  List<WorkOrder> _cancelledWorkOrders = [];

  List<WorkOrder> get homeScreenOrders => [..._homeScreenOrders];
  List<WorkOrder> get pendingWorkOrders => [..._pendingWorkOrders];
  List<WorkOrder> get completedWorkOrders => [..._completedWorkOrders];
  List<WorkOrder> get cancelledWorkOrders => [..._cancelledWorkOrders];

  int _limit = 10;

  List normalCancellationCharges = [];
  List expressCancellationCharges = [];

  Map<String, dynamic> savedWorkOrder = {};

  saveWorkOrderData(String key,
      {String? value,
      List? documents,
      List? audioNotes,
      required String service}) {
    //
    if (savedWorkOrder['service'] != null &&
        savedWorkOrder['service'] != service) {
      savedWorkOrder = {};
    }

    savedWorkOrder['service'] = service;

    if (value != null && value.isNotEmpty) {
      savedWorkOrder[key] = value;
    }
    if (documents != null && documents.isNotEmpty) {
      savedWorkOrder[key] = documents;
    }
    if (audioNotes != null && audioNotes.isNotEmpty) {
      savedWorkOrder[key] = audioNotes;
    }
  }

  clearSavedService() {
    savedWorkOrder = {};
  }

  clearOrders(String status) {
    if (status == 'Pending') {
      _pendingWorkOrders.clear();
    } else if (status == 'Completed') {
      _completedWorkOrders.clear();
    } else {
      _cancelledWorkOrders.clear();
    }
  }

  getCancellationEligibility({
    required String accessToken,
    required String query,
  }) async {
    try {
      final url =
          '${webApi['domain']}${endPoint['getCancellationEligibility']}$query';

      final response = await RemoteServices.httpRequest(
          method: 'GET', url: url, accessToken: accessToken);

      if (response['success']) {
        normalCancellationCharges =
            response['charges']['value']['normalCancellationCharges'];
        expressCancellationCharges =
            response['charges']['value']['expressCancellationCharges'];
        notifyListeners();
      }
      return response;
      //
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check refund eligibility'
      };
    }
  }

  checkListAndAddFileToOrder(
      List<WorkOrder> list, String workOrderId, file, audio) {
    int i = list.indexWhere((element) => element.id == workOrderId);

    if (i != -1) {
      if (file != null) {
        list[i].documents!.add(file);
      }
      if (audio != null) {
        list[i].audioNotes!.add(audio);
      }
    }
  }

  addFileToOrder({required workOrderId, file, audio}) {
    checkListAndAddFileToOrder(_homeScreenOrders, workOrderId, file, audio);
    checkListAndAddFileToOrder(_pendingWorkOrders, workOrderId, file, audio);
    checkListAndAddFileToOrder(_completedWorkOrders, workOrderId, file, audio);
    checkListAndAddFileToOrder(_cancelledWorkOrders, workOrderId, file, audio);

    notifyListeners();
  }

  updateOrderInHomeScreenList(WorkOrder wo) {
    int i = _homeScreenOrders.indexWhere((element) => element.id == wo.id);
    if (i != -1) {
      _homeScreenOrders[i] = wo;
    } else {
      _homeScreenOrders.add(wo);
    }
  }

  updateOrderInPendingList(WorkOrder wo) {
    int i = _pendingWorkOrders.indexWhere((element) => element.id == wo.id);
    if (i != -1) {
      if (wo.serviceStatus != 'Completed' && wo.serviceStatus != 'Cancelled') {
        _pendingWorkOrders[i] = wo;
      } else {
        _pendingWorkOrders.removeAt(i);
      }
    } else if (wo.serviceStatus != 'Completed' &&
        wo.serviceStatus != 'Cancelled') {
      _pendingWorkOrders.add(wo);
    }
  }

  updateOrderInCancelledList(WorkOrder wo) {
    int i = _cancelledWorkOrders.indexWhere((element) => element.id == wo.id);
    if (i != -1) {
      if (wo.serviceStatus == 'Cancelled') {
        _cancelledWorkOrders[i] = wo;
      } else {
        _cancelledWorkOrders.removeAt(i);
      }
    } else if (wo.serviceStatus == 'Cancelled') {
      _cancelledWorkOrders.add(wo);
    }
  }

  updateOrderInCompletedList(WorkOrder wo) {
    int i = _completedWorkOrders.indexWhere((element) => element.id == wo.id);
    if (i != -1) {
      if (wo.serviceStatus == 'Completed') {
        _completedWorkOrders[i] = wo;
      } else {
        _completedWorkOrders.removeAt(i);
      }
    } else if (wo.serviceStatus == 'Completed') {
      _completedWorkOrders.add(wo);
    }
  }

  fetchSingleWorkOrderById(
      {required String accessToken, required String orderId}) async {
    try {
      final url = '${webApi['domain']}${endPoint['fetchSingleWorkOrderById']}';
      final response = await RemoteServices.httpRequest(
          method: 'POST',
          url: url,
          body: {'orderId': orderId},
          accessToken: accessToken);

      if (response['success']) {
        final WorkOrder wo = WorkOrder.jsonToServiceRequest(response['result']);
        response['result'] = wo;

        // Home Screen Orders
        updateOrderInHomeScreenList(wo);
        // Pending Orders
        updateOrderInPendingList(wo);
        // Cancelled Orders
        updateOrderInCancelledList(wo);
        // Completed Orders
        updateOrderInCompletedList(wo);
      }

      notifyListeners();

      return response;
    } catch (e) {
      return {'success': false};
    }
  }

  checkEligibiltyForInstantCashbackDiscount(
      String accessToken, num totalAmount) async {
    try {
      final url =
          '${webApi['domain']}${endPoint['checkEligibiltyForInstantCashbackDiscount']}';

      final response = await RemoteServices.httpRequest(
          method: 'POST',
          url: url,
          body: {'totalAmount': totalAmount},
          accessToken: accessToken);

      return response;
    } catch (e) {
      return {
        'success': false,
        'isEligible': false,
        'message': 'Failed to fetch service requests'
      };
    }
  }

  createWorkOrder(
      {required Map<String, String> serviceBody,
      required Map<String, String> files,
      required String accessToken}) async {
    try {
      final url = '${webApi['domain']}${endPoint['createWorkOrder']}';
      final body = serviceBody;
      final response = await RemoteServices.formDataRequest(
          method: 'POST',
          url: url,
          body: body,
          files: files,
          accessToken: accessToken);
      if (response['success']) {
        final newServiceRequest =
            WorkOrder.jsonToServiceRequest(response['result']);
        // _homeScreenOrders.insert(0, newServiceRequest);
        response['result'] = newServiceRequest;
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to place service request order'
      };
    }
  }

  fetchWorkOrdersByUserId({
    required String type,
    required String accessToken,
    bool refresh = false,
  }) async {
    try {
      int skip = 0;
      if (refresh || type == '') {
        skip = 0;
      } else if (type == 'Pending') {
        skip = _pendingWorkOrders.length;
      } else if (type == 'Completed') {
        skip = _completedWorkOrders.length;
      } else if (type == 'Cancelled') {
        skip = _cancelledWorkOrders.length;
      }

      final url =
          '${webApi['domain']}${endPoint['fetchWorkOrdersByUserId']}?type=$type&skip=$skip&limit=${_limit}';

      final response = await RemoteServices.httpRequest(
          method: 'GET', url: url, accessToken: accessToken);

      if (response['success']) {
        List<WorkOrder> fetchedOrders = [];

        response['result'].forEach((request) {
          fetchedOrders.add(WorkOrder.jsonToServiceRequest(request));
        });

        if (skip == 0) {
          if (type == 'Pending') {
            _pendingWorkOrders = fetchedOrders;
          } else if (type == 'Completed') {
            _completedWorkOrders = fetchedOrders;
          } else if (type == 'Cancelled') {
            _cancelledWorkOrders = fetchedOrders;
          } else {
            _homeScreenOrders = fetchedOrders;
          }
        } else {
          if (type == 'Pending') {
            _pendingWorkOrders.addAll(fetchedOrders);
          } else if (type == 'Completed') {
            _completedWorkOrders.addAll(fetchedOrders);
          } else if (type == 'Cancelled') {
            _cancelledWorkOrders.addAll(fetchedOrders);
          } else {
            _homeScreenOrders.addAll(fetchedOrders);
          }
        }
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch service requests'};
    }
  }

  fetchChatRoomById({
    required String chatRoomId,
    required String accessToken,
  }) async {
    try {
      final url = '${webApi['domain']}${endPoint['fetchChatRoomById']}';
      final body = {"chatRoomId": chatRoomId};
      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);

      if (response['success']) {
        response['result'] = response['result']['_id'];
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch chat room'};
    }
  }

  submitFeedback(
      {bool fromHomeScreen = false,
      required Map feedbackBody,
      required String accessToken}) async {
    try {
      final url = '${webApi['domain']}${endPoint['submitFeedback']}';
      final body = feedbackBody;
      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);
      if (response['success']) {
        final updatedRequest =
            WorkOrder.jsonToServiceRequest(response['result']);
        // if (fromHomeScreen) {
        int i = _homeScreenOrders
            .indexWhere((req) => req.id == feedbackBody['workOrderId']);
        if (i != -1) {
          _homeScreenOrders[i] = updatedRequest;
        }
        // } else {
        i = -1;
        i = _completedWorkOrders
            .indexWhere((req) => req.id == feedbackBody['workOrderId']);
        if (i != -1) {
          _completedWorkOrders[i] = updatedRequest;
        }
        // }
        response['result'] = updatedRequest;
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to submit feedback'};
    }
  }

  updateWorkOrderTransactionStatus({
    required String workOrderId,
    String status = '',
    String convertToExpressTransactionStatus = '',
    required String accessToken,
  }) async {
    try {
      final url =
          '${webApi['domain']}${endPoint['updateWorkOrderTransactionStatus']}';
      final body = {
        "workOrderId": workOrderId,
        "status": status,
        "convertToExpressTransactionStatus": convertToExpressTransactionStatus,
      };
      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);
      if (response['success']) {}
      notifyListeners();
      return response;
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to update transaction status'
      };
    }
  }

  addServiceByServiceStatus(String status, WorkOrder request) {
    if (status == 'Pending') {
      _pendingWorkOrders.add(request);
    } else if (status == 'Completed') {
      _completedWorkOrders.add(request);
    } else if (status == 'all') {
      _homeScreenOrders.add(request);
    }
  }

  updateWorkOrderStatus(
      {required String currentStatus,
      required Map serviceBody,
      bool fromHomeScreen = false,
      required String accessToken}) async {
    try {
      final url = '${webApi['domain']}${endPoint['updateWorkOrderStatus']}';
      final body = serviceBody;
      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);
      //
      if (response['success']) {
        //
        final updatedRequest =
            WorkOrder.jsonToServiceRequest(response['result']);
        response['result'] = updatedRequest;

        // Home Screen Orders
        updateOrderInHomeScreenList(updatedRequest);
        // Pending Orders
        updateOrderInPendingList(updatedRequest);
        // Cancelled Orders
        updateOrderInCancelledList(updatedRequest);
        // Completed Orders
        updateOrderInCompletedList(updatedRequest);
        //
        // if (fromHomeScreen) {
        //   int i = _homeScreenOrders
        //       .indexWhere((req) => req.id == serviceBody['workOrderId']);
        //   if (i != -1) {
        //     _homeScreenOrders[i] = updatedRequest;
        //     addServiceByServiceStatus(
        //         serviceBody['status'], _homeScreenOrders[i]);
        //   }
        //   //
        // } else if (currentStatus == 'Pending') {
        //   int i = _pendingWorkOrders
        //       .indexWhere((req) => req.id == serviceBody['workOrderId']);
        //   if (i != -1) {
        //     _pendingWorkOrders[i] = updatedRequest;
        //     addServiceByServiceStatus(
        //         serviceBody['status'], _pendingWorkOrders[i]);
        //     _pendingWorkOrders.removeAt(i);
        //   }
        // }
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to update service status'};
    }
  }

  insertServiceRequest(WorkOrder workOrder) {
    _homeScreenOrders.insert(0, workOrder);
    notifyListeners();
  }

  convertToExpress({
    required String accessToken,
    required Map body,
  }) async {
    try {
      final url = '${webApi['domain']}${endPoint['convertToExpress']}';

      final response = await RemoteServices.httpRequest(
        method: 'POST',
        url: url,
        body: body,
        accessToken: accessToken,
      );
      //
      if (response['success']) {
        //
        // final updatedRequest =
        //     WorkOrder.jsonToServiceRequest(response['result']);
        // response['result'] = updatedRequest;
        //
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to convert to express'};
    }
  }
}
