import 'package:flutter/material.dart';

class GlobalSettingsController {
  static final GlobalSettingsController _instance = GlobalSettingsController._internal();
  factory GlobalSettingsController() => _instance;
  GlobalSettingsController._internal();

  Color pencilColor = Colors.black;
  String fontFamily = 'Roboto';
  double fontSize = 18.0;
  double strokeWidth = 3.0;
}
