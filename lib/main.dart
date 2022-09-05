import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:localstorage/localstorage.dart';
import 'package:o2click/chatModule/providers/chat_provider.dart';
import 'package:o2click/navigation/navigationService.dart';
import 'package:o2click/notificationModule/providers/notificationProvider.dart';
import 'package:o2click/servicesModule/providers/service_provider.dart';
import 'package:o2click/transactionModule/providers/transaction_provider.dart';
import 'package:o2click/workOrderModule/providers/work_order_provider.dart';
import 'package:o2click/workOrderModule/screens/record_audio_note_screen.dart';
import 'authModule/screens/on_board_screen.dart';
import 'commonWidgets/localNotificationService.dart';
import '../../homeModule/providers/homeProvider.dart';
import '../../authModule/providers/authProvider.dart';
import '../../authModule/screens/splash_screen.dart';
import '../../themeManager.dart';
import 'package:provider/provider.dart';

final LocalStorage storage = LocalStorage('O2CLICK');

final GlobalKey<NavigatorState> navigatorKey = new GlobalKey<NavigatorState>();

// Future<void> backgroundHandler(RemoteMessage message) async {
//   print(message.notification!.body.toString());
//   print(message.notification!.title);
// }

awaitStorageReady() async {
  await storage.ready;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // FirebaseMessaging.onBackgroundMessage(backgroundHandler);

  return runApp(ChangeNotifierProvider<ThemeNotifier>(
    create: (_) => new ThemeNotifier(),
    child: MyApp(),
  ));
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeNotifier()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => ServiceProvider()),
        ChangeNotifierProvider(create: (_) => WorkOrderProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => TransactionProvider()),
      ],
      child: Consumer<ThemeNotifier>(
        builder: (context, theme, _) => MaterialApp(
            navigatorKey: navigatorKey,
            builder: (context, child) {
              return MediaQuery(
                child: child!,
                data: MediaQuery.of(context).copyWith(textScaleFactor: 1.0),
              );
            },
            title: 'O2Click',
            theme: theme.getTheme(),
            debugShowCheckedModeBanner: false,
            // home: BottomNavBar(),
            // home: OnBoardScreen('', ''),
            initialRoute: '/',
            onGenerateRoute: generateRoute,
            // home: BottomNavBar(
            //   index: 0,
            // ),
            navigatorObservers: [
              // FirebaseAnalyticsObserver(analytics: analytics),
            ],
            routes: {
              // '/': (BuildContext context) => RecordAudioNoteScreen(index: 1),
              '/': (BuildContext context) => SplashScreen(),
              // '/SplashScreen': (BuildContext context) => SplashScreen(),
              // '/LoginScreen': (BuildContext context) => LoginScreen(),
            }),
      ),
    );
  }
}
