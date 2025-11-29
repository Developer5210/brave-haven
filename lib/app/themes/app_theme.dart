// import 'package:flutter/material.dart';

// import 'colors.dart';

// class AppTheme {
//   static ThemeData get lightTheme {
//     return ThemeData(
//       useMaterial3: true,
//       colorScheme: const ColorScheme.light(
//         primary: MyAppColors.primary,
//         secondary: MyAppColors.secondary,
//         surface: MyAppColors.surface,
//         error: MyAppColors.error,
//         onPrimary: MyAppColors.onPrimary,
//         onSecondary: MyAppColors.onSecondary,
//         onSurface: MyAppColors.onSurface,
//         onError: MyAppColors.onError,
//       ),
//       appBarTheme: const AppBarTheme(
//         backgroundColor: MyAppColors.primary,
//         foregroundColor: MyAppColors.onPrimary,
//         elevation: 0,
//       ),
//       elevatedButtonTheme: ElevatedButtonThemeData(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: MyAppColors.primary,
//           foregroundColor: MyAppColors.onPrimary,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         ),
//       ),
//     );
//   }

//   static ThemeData get darkTheme {
//     return ThemeData(
//       useMaterial3: true,
//       colorScheme: const ColorScheme.dark(
//         primary: MyAppColors.primary,
//         secondary: MyAppColors.secondary,
//       ),
//     );
//   }


import 'package:app/app/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppTheme {
  static ThemeData getTheme(BuildContext context) {
    return ThemeData(
      fontFamily: "Inter",
      primaryColor: MyAppColors.primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor:  MyAppColors.primary,
      ),
      useMaterial3: true,
      // dialogTheme: DialogTheme(backgroundColor: AppColors.dialogTheme),
      timePickerTheme: TimePickerThemeData(backgroundColor: MyAppColors.dialogTheme),
      datePickerTheme: DatePickerThemeData(backgroundColor: MyAppColors.dialogTheme,),
      scaffoldBackgroundColor: MyAppColors.scaffoldColor,
      appBarTheme:  AppBarTheme(
        backgroundColor: MyAppColors.bgColor,
        shadowColor: MyAppColors.white,
        surfaceTintColor: MyAppColors.white,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: MyAppColors.white,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
    );
  }
}
