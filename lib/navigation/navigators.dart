import 'package:flutter/material.dart';

import '../main.dart';

Future<dynamic> push(BuildContext context, String routeName,
        {Object? arguments}) =>
    navigatorKey.currentState!.pushNamed(routeName, arguments: arguments);

Future<dynamic> pushReplacement(BuildContext context, String routeName,
        {Object? arguments}) =>
    navigatorKey.currentState!
        .pushReplacementNamed(routeName, arguments: arguments);

Future<dynamic> pushAndRemoveUntil(BuildContext context, String routeName,
        {Object? arguments}) =>
    navigatorKey.currentState!.pushNamedAndRemoveUntil(
        routeName, (route) => false,
        arguments: arguments);

pop(context) => navigatorKey.currentState!.pop(context);

dataPop(context, data) => navigatorKey.currentState!.pop(data);
