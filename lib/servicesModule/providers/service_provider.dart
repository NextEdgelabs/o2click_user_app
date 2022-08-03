import 'package:flutter/cupertino.dart';
import 'package:o2click/servicesModule/models/service_model.dart';

import '../../api.dart';
import '../../http_helper.dart';

class ServiceProvider with ChangeNotifier {
  List<Service> _services = [];

  List<Service> get services => [..._services];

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
}
