import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kPrimaryColor = Color(0xFFff9c00);
const kPrimaryLightColor = Color(0xFFfed8b0);
const primaryColor = Color(0xFF506476);
const secondaryColor = Color(0xFF26A69A); // New secondary color

const accentColor = Color(0xFF3b4c5c);
const Color backColor = Color(0xffF6F6F6);
const Color whiteColor = Color(0xffffffff);
const double defaultPadding = 16.0;

String dateD = DateFormat('yyyy/MM/dd').format(
  DateTime(DateTime.now().year - 1, DateTime.now().month, DateTime.now().day),
);
String dateF = DateFormat('yyyy/MM/dd').format(DateTime.now());

const String UrlApi = "http://localhost:5187/api/";

removeValues() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  prefs.clear();
}

class Constants {
  static Color TextColor = Colors.blueGrey[600]!;
  static Color greyLight = Colors.white70;
  static Color greybluelight = const Color(0xFFA7B4C5);
  static String? token;
  static const String baseUrl = 'http://localhost:5187';
  
  static String get urlApi => '$baseUrl/api/';
  static const String googleMapsApiKey = 'AIzaSyDFyBFP8QYuOxFReHw75La66IjOtKjh72Q' ;
  static String? getToken() {
    return token;
  }

  static void setToken(String? newToken) {
    token = newToken;
  }
}

class ButtonSizes {
  static const mobilePadding = EdgeInsets.symmetric(
    vertical: 14,
    horizontal: 16,
  );
  static const tabletPadding = EdgeInsets.symmetric(
    vertical: 16,
    horizontal: 20,
  );
  static const webPadding = EdgeInsets.symmetric(vertical: 20, horizontal: 24);

  static const mobileIconSize = 20.0;
  static const tabletIconSize = 22.0;
  static const webIconSize = 24.0;

  static const mobileTextSize = 16.0;
  static const tabletTextSize = 17.0;
  static const webTextSize = 18.0;

  static const mobileSpacing = 8.0;
  static const tabletSpacing = 10.0;
  static const webSpacing = 12.0;
}

