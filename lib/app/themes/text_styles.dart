import 'package:app/app/themes/colors.dart';
import 'package:flutter/material.dart';


class AppStyles {
  static TextStyle heading({
    double fontSize = 38,
    Color color = MyAppColors.themeText,
    FontWeight fontWeight = FontWeight.bold,
    double height = 1.2,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFamily: "Inter",
    );
  }
  static TextStyle heading2({
    double fontSize = 28,
    Color color = MyAppColors.themeText,
    FontWeight fontWeight = FontWeight.bold,
    double height = 1.2,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFamily: "Inter",
    );
  }
 static TextStyle subHeading({
    double fontSize = 20,
    Color color = MyAppColors.themeText,
    FontWeight fontWeight = FontWeight.bold,
    double height = 1.2,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFamily: "Inter",
    );
  }
   static TextStyle subHeading2({
    double fontSize = 18,
    Color color = MyAppColors.themeText,
    FontWeight fontWeight = FontWeight.bold,
    double height = 1.2,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFamily: "Inter",
    );
  }
   static TextStyle subBody({
    double fontSize = 18,
   Color color = MyAppColors.themeText,
    FontWeight fontWeight = FontWeight.normal,
      double? height,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFamily: "Inter",
    );
  }
  static TextStyle body({
    double fontSize = 16,
    Color color = MyAppColors.themeText,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
  }) {
    return TextStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height,
      fontFamily: "Inter",
    );
  }

  static TextStyle link({
    double fontSize = 14,
    Color color = Colors.blue,
    FontWeight fontWeight = FontWeight.w600,
    TextDecoration decoration = TextDecoration.underline,
  }) {
    return TextStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      decoration: decoration,
      fontFamily: "Inter",
    );
  }
  static TextStyle error({
    double fontSize = 14,
    Color color = Colors.red,
    FontWeight fontWeight = FontWeight.w600,
    TextDecoration decoration = TextDecoration.underline,
  }) {
    return TextStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      decoration: decoration,
      fontFamily: "Inter",
    );
  }
    static TextStyle body2({
    double fontSize = 14,
    Color color = MyAppColors.themeText,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
  }) {
    return TextStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height,
      fontFamily: "Inter",
    );
  }
   static TextStyle body3({
    double fontSize = 12,
    Color color = MyAppColors.textLight,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
  }) {
    return TextStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height,
      fontFamily: "Inter",
    );
  }
   static TextStyle body4({
    double fontSize = 10,
    Color color = MyAppColors.textLight,
    FontWeight fontWeight = FontWeight.normal,
    double? height,
  }) {
    return TextStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height,
      fontFamily: "Inter",
    );
  }
}
