import 'package:app/app/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  static ThemeData getTheme(BuildContext context) {
    return ThemeData(
      fontFamily: "Inter",
      primaryColor: MyAppColors.primary,
      colorScheme: ColorScheme.fromSeed(seedColor: MyAppColors.primary),
      useMaterial3: true,
      timePickerTheme: TimePickerThemeData(
        backgroundColor: MyAppColors.dialogTheme,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: MyAppColors.dialogTheme,
      ),
      scaffoldBackgroundColor: MyAppColors.scaffoldColor,
      appBarTheme: AppBarTheme(
        backgroundColor: MyAppColors.bgColor,
        shadowColor: MyAppColors.white,
        surfaceTintColor: MyAppColors.white,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent, // Change this to transparent
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light, // For iOS
        ),
      ),
    );
  }
}
