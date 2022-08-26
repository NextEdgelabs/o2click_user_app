import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:o2click/homeModule/models/promotional_banner_model.dart';

import '../../api.dart';
import '../../http_helper.dart';

class HomeProvider with ChangeNotifier {
  List<PromotionalBanner> _banners = [
    PromotionalBanner(id: 'id1', banner: '', path: 'route', link: ''),
    PromotionalBanner(id: 'id2', banner: '', path: 'route', link: ''),
    PromotionalBanner(id: 'id3', banner: '', path: 'route', link: '')
  ];
  List<PromotionalBanner> get banners => [..._banners];

  fetchBanners({required String accessToken}) async {
    try {
      final List<PromotionalBanner> fetchedBanners = [];
      final url = '${webApi['domain']}${endPoint['fetchBanners']}';

      final response = await RemoteServices.httpRequest(
          method: 'GET', url: url, accessToken: accessToken);

      if (response['success']) {
        response['result'].forEach((banner) {
          fetchedBanners.add(PromotionalBanner.jsonToBanner(banner));
        });
        _banners = fetchedBanners;
      }
      notifyListeners();
      return response;
    } catch (e) {
      return {'success': false, 'message': 'Failed to fetch service requests'};
    }
  }
}
