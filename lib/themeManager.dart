import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import './storageManager.dart';

class ThemeNotifier with ChangeNotifier {
  final darkTheme = ThemeData(
    primarySwatch: Colors.grey,
    primaryColor: Colors.black,
    brightness: Brightness.dark,
    accentColor: Colors.white,
    fontFamily: 'Poppins',
    backgroundColor: const Color(0xFF212121),
    disabledColor: Colors.purple[300],
    accentIconTheme: IconThemeData(color: Colors.black),
    dividerColor: Colors.black12,
    textTheme: TextTheme(
      headline1: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        color: Color(0xff707070),
      ),
      headline2: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      headline3: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: .30,
      ),
      //HintText
      headline4: TextStyle(
        color: Color(0xff6E7271),
        fontSize: 15,
        letterSpacing: .30,
        fontWeight: FontWeight.w600,
      ),
      //Form Title
      headline5: TextStyle(
        letterSpacing: .50,
        color: Color(0xff242530).withOpacity(0.47),
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      headline6: TextStyle(
          color: Colors.black, fontSize: 26, fontWeight: FontWeight.bold),
      bodyText2: TextStyle(fontSize: 14.0, fontFamily: 'Rubik'),
    ),
  );

  final lightTheme = ThemeData(
    primaryColor: Color(0xFFFA7C59),
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(primary: Color(0xFFFA7C59)),
    buttonColor: Color(0xFFFA7C59),
    accentColor: Color(0xffECA215),
    fontFamily: 'Poppins',
    backgroundColor: const Color(0xFFE5E5E5),
    accentIconTheme: IconThemeData(color: Colors.white),
    dividerColor: Colors.white54,
    disabledColor: Colors.purple[300],
    textTheme: TextTheme(
      headline1: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.black,
      ),
      headline2: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black,
      ),
      //Title
      headline3: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.black,
        letterSpacing: .30,
      ),
      //HintText
      headline4: TextStyle(
        color: Color(0xff6E7271),
        fontSize: 22,
        letterSpacing: .30,
        fontWeight: FontWeight.w600,
      ),
      //Form Title
      headline5: TextStyle(
        letterSpacing: .50,
        color: Color(0xff242530).withOpacity(0.47),
        fontSize: 22,
        fontWeight: FontWeight.w600,
      ),
      headline6: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: Color(0xff828080),
      ),
      bodyText2: TextStyle(fontSize: 14.0, fontFamily: 'Rubik'),
    ),
  );

  ThemeData? _themeData;
  ThemeData? getTheme() => _themeData;

  ThemeNotifier() {
    StorageManager.readData('themeMode').then((value) {
      print('value read from storage: ' + value.toString());
      var themeMode = value ?? 'light';
      if (themeMode == 'light') {
        _themeData = lightTheme;
      } else {
        print('setting dark theme');
        _themeData = darkTheme;
      }
      notifyListeners();
    });
  }

  void setDarkMode() async {
    _themeData = darkTheme;
    StorageManager.saveData('themeMode', 'dark');
    notifyListeners();
  }

  void setLightMode() async {
    _themeData = lightTheme;
    StorageManager.saveData('themeMode', 'light');
    notifyListeners();
  }
}
