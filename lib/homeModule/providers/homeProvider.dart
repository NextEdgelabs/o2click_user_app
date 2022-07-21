import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:o2click/homeModule/models/promotional_banner_model.dart';

import '../../api.dart';

class HomeProvider with ChangeNotifier {
  List<PromotionalBanner> _banners = [
    PromotionalBanner(id: 'id1', banner: '', route: 'route'),
    PromotionalBanner(id: 'id2', banner: '', route: 'route'),
    PromotionalBanner(id: 'id3', banner: '', route: 'route')
  ];
  List<PromotionalBanner> get banners => [..._banners];
}
