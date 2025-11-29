import 'package:app/app/themes/colors.dart';
import 'package:flutter/material.dart';

abstract class MyTexts {
  static Widget basic(String title, {Color? color}) => Text(
    title,
    style: TextStyle(
      fontSize: 16.0,
      color: color ?? MyAppColors.surface,
      fontWeight: FontWeight.w400,
    ),
  );
static Widget small(String title, {Color? color}) => Text(
    title,
    style: TextStyle(
      fontSize: 12.0,
      color: color ?? MyAppColors.surface,
      fontWeight: FontWeight.w400,
    ),
  );
  static Widget h1(String title, {Color? color}) => Text(
    title,
    style: TextStyle(
      color: color ?? MyAppColors.primary,
      fontWeight: FontWeight.bold,
      fontSize: 32,
    ),
  );

  ///Old app
  static Widget indoorCycling(String indoorCycling) => Text(
    maxLines: 1,
    indoorCycling,
    textAlign: TextAlign.center,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(fontFamily: 'Marcellus', fontSize: 16.0),
  );

  static Widget simple({
    String text = 'String',
    FontWeight fontWeight = FontWeight.normal,
    TextAlign align = TextAlign.start,
    double? fontSize,
    int maxLines = 1,
    Color? color,
  }) => Text(
    text,
    maxLines: maxLines,
    textAlign: align,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontFamily: 'Poppins',
    ),
  );

  static rich(String text1, String text2, {Color? color}) => RichText(
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    text: TextSpan(
      style: TextStyle(
        height: 2,
        color: color ?? Colors.black87,
        fontFamily: 'Poppins',
        fontSize: 14,
      ),
      children: [
        TextSpan(
          text: text1,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        TextSpan(text: text2),
      ],
    ),
  );

  static double getFontSize(double width) => width < 250
      ? 16
      : width < 400
      ? 18
      : width < 450
      ? 20
      : width < 500
      ? 22
      : width < 550
      ? 24
      : width < 600
      ? 26
      : 28;
}
