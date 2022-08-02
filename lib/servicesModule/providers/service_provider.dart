import 'package:flutter/cupertino.dart';
import 'package:o2click/servicesModule/models/service_model.dart';
import 'package:o2click/servicesModule/models/service_request_model.dart';

import '../../api.dart';
import '../../http_helper.dart';

class ServiceProvider with ChangeNotifier {
  List<Service> _services = [];
  List<ServiceRequest> _serviceRequests = [];
  List<ServiceRequest> _pendingServiceRequests = [];
  List<ServiceRequest> _completedServiceRequests = [];
  List<ServiceRequest> _cancelledServiceRequests = [];

  List<Service> get services => [..._services];
  List<ServiceRequest> get serviceRequests => [..._serviceRequests];
  List<ServiceRequest> get pendingServiceRequests =>
      [..._pendingServiceRequests];
  List<ServiceRequest> get completedServiceRequests =>
      [..._completedServiceRequests];
  List<ServiceRequest> get cancelledServiceRequests =>
      [..._cancelledServiceRequests];

  fetchAllServices(
      {required Map serviceBody, required String accessToken}) async {
    try {
      final url = '${webApi['domain']}${endPoint['fetchAllServices']}';
      final body = serviceBody;
      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);
      _services.clear();
      if (response['success']) {
        response['result'].forEach((service) {
          final newService = Service.jsonToService(service);
          _services.add(newService);
        });
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch services'};
    }
  }

  createServiceRequest(
      {required Map<String, String> serviceBody,
      required Map<String, String> files,
      required String accessToken}) async {
    try {
      final url = '${webApi['domain']}${endPoint['createServiceRequest']}';
      final body = serviceBody;
      final response = await RemoteServices.formDataRequest(
          method: 'POST',
          url: url,
          body: body,
          files: files,
          accessToken: accessToken);
      if (response['success']) {
        final newServiceRequest =
            ServiceRequest.jsonToServiceRequest(response['result']);
        // _serviceRequests.insert(0, newServiceRequest);
        response['result'] = newServiceRequest;
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to send service request'};
    }
  }

  fetchServiceRequestsByUserId(
      {required Map serviceBody, required String accessToken}) async {
    try {
      final url =
          '${webApi['domain']}${endPoint['fetchServiceRequestsByUserId']}';
      final body = serviceBody;
      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);
      if (serviceBody['type'] == 'Pending') {
        _pendingServiceRequests.clear();
      } else if (serviceBody['type'] == 'Completed') {
        _completedServiceRequests.clear();
      } else if (serviceBody['type'] == 'Cancelled') {
        _cancelledServiceRequests.clear();
      } else {
        _serviceRequests.clear();
      }

      if (response['success']) {
        response['result'].forEach((request) {
          final newServiceRequest =
              ServiceRequest.jsonToServiceRequest(request);
          if (serviceBody['type'] == 'Pending') {
            _pendingServiceRequests.add(newServiceRequest);
          } else if (serviceBody['type'] == 'Completed') {
            _completedServiceRequests.add(newServiceRequest);
          } else if (serviceBody['type'] == 'Cancelled') {
            _cancelledServiceRequests.add(newServiceRequest);
          } else {
            _serviceRequests.add(newServiceRequest);
          }
        });
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch service requests'};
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
            ServiceRequest.jsonToServiceRequest(response['result']);
        if (fromHomeScreen) {
          int i = _serviceRequests
              .indexWhere((req) => req.id == feedbackBody['serviceRequestId']);
          if (i != -1) {
            _serviceRequests[i] = updatedRequest;
          }
        } else {
          int i = _completedServiceRequests
              .indexWhere((req) => req.id == feedbackBody['serviceRequestId']);
          if (i != -1) {
            _completedServiceRequests[i] = updatedRequest;
          }
        }
        response['result'] = updatedRequest;
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to submit feedback'};
    }
  }

  updateServiceRequestTransactionStatus(
      {required String serviceRequestId,
      required String status,
      required String accessToken}) async {
    try {
      final url =
          '${webApi['domain']}${endPoint['updateServiceRequestTransactionStatus']}';
      final body = {"serviceRequestId": serviceRequestId, "status": status};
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

  addServiceByServiceStatus(String status, ServiceRequest request) {
    if (status == 'Pending') {
      _pendingServiceRequests.add(request);
    } else if (status == 'Completed') {
      _completedServiceRequests.add(request);
    } else if (status == 'all') {
      _serviceRequests.add(request);
    }
  }

  updateServiceRequestStatus(
      {required String currentStatus,
      required Map serviceBody,
      bool fromHomeScreen = false,
      required String accessToken}) async {
    try {
      final url =
          '${webApi['domain']}${endPoint['updateServiceRequestStatus']}';
      final body = serviceBody;
      final response = await RemoteServices.httpRequest(
          method: 'POST', url: url, body: body, accessToken: accessToken);
      if (response['success']) {
        final updatedRequest =
            ServiceRequest.jsonToServiceRequest(response['result']);
        if (fromHomeScreen) {
          int i = _serviceRequests
              .indexWhere((req) => req.id == serviceBody['serviceRequestId']);
          if (i != -1) {
            _serviceRequests[i] = updatedRequest;
            addServiceByServiceStatus(
                serviceBody['status'], _serviceRequests[i]);
          }
        } else if (currentStatus == 'Pending') {
          int i = _pendingServiceRequests
              .indexWhere((req) => req.id == serviceBody['serviceRequestId']);
          if (i != -1) {
            _pendingServiceRequests[i] = updatedRequest;
            addServiceByServiceStatus(
                serviceBody['status'], _pendingServiceRequests[i]);
            _pendingServiceRequests.removeAt(i);
          }
        }
      } else if (response['result'] != null) {
        final updatedRequest =
            ServiceRequest.jsonToServiceRequest(response['result']);
        int i = _serviceRequests
            .indexWhere((req) => req.id == serviceBody['serviceRequestId']);
        if (i != -1) {
          _serviceRequests[i] = updatedRequest;
          response['result'] = updatedRequest;
        }
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to update service status'};
    }
  }

  insertServiceRequest(ServiceRequest serviceRequest) {
    _serviceRequests.insert(0, serviceRequest);
    notifyListeners();
  }
}
