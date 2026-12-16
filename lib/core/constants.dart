// ignore_for_file: constant_identifier_names

import 'package:flutter/material.dart';

class Constants {
  static const String empty = "";
  static const int zero = 0;
  static const double zeroDouble = 0.0;
  static const String defaultLanguage = 'en';
  static const String arLanguage = 'ar';
  static const String enLanguage = 'en';
  static const String arFont = 'Alexandria';
  static const String enFont = 'Poppins';
  static const int splashDelay = 2;

  static const double defaultRadius = 14.0;
  static const double defaultSmallRadius = 8.0;
  static const double defaultPadding = 16.0;
  static const double defaultSmallPadding = 8.0;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
  ];
  static const String translationsPath = "assets/translations";

  static const String appName = "DON'T TAP!";
  static const String appVersion = "1.0.0";
}
