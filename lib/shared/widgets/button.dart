import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';
import 'text.dart';

abstract class MyButtons {
  static Widget basic({
    required VoidCallback onPressed,
    String title = '',
    double? height,
    double? width,
    Color? color,
    Color? textColor,
  }) => _basic(onPressed, title, height, width, color, textColor, false, null);

  static BoxDecoration _btnDecoration(color, showShadow) {
    var mColor = color ?? MyAppColors.primary;
    return BoxDecoration(
      color: mColor,
      borderRadius: BorderRadius.circular(16),
      gradient: LinearGradient(
        colors: [MyAppColors.primary, MyAppColors.primaryDark],
      ),
      boxShadow: showShadow
          ? [
              BoxShadow(
                color: mColor.withValues(alpha: 0.8),
                offset: const Offset(0, 5),
                blurRadius: 16,
              ),
            ]
          : [],
    );
  }

  static Widget _basic(
    VoidCallback onPressed,
    String title,
    double? height,
    double? width,
    Color? color,
    Color? textColor,
    bool loading,
    String? loadingText,
  ) => InkWell(
    onTap: loading ? null : onPressed,
    child: Container(
      width: width,
      height: height ?? 50,
      alignment: Alignment.center,
      decoration: _btnDecoration(color, false),
      child: loading
          ? loadingText == null
                ? _simpleLoading(color: MyAppColors.onPrimary)
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MyTexts.simple(
                        fontSize: 16,
                        text: loadingText,
                        color: textColor ?? MyAppColors.onPrimary,
                      ),
                      SizedBox(width: 16.0),
                      _simpleLoading(color: MyAppColors.onPrimary),
                    ],
                  )
          : MyTexts.basic(title),
    ),
  );

  static Widget text({required String text, required VoidCallback onTap}) =>
      InkWell(
        onTap: onTap,
        child: Text(
          text,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
            color: Colors.black87,
          ),
        ),
      );

  static Widget text1({
    required String string,
    required String string1,
    required VoidCallback onTap,
  }) => Wrap(
    alignment: WrapAlignment.center,
    children: [
      Text(
        string,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(fontFamily: 'Poppins', color: Colors.black87),
      ),
      SizedBox(width: 4.0),
      text(text: string1, onTap: onTap),
    ],
  );

  static Widget imageIcon({
    String? assetUrl,
    String? networkUrl,
    required VoidCallback? onTap,
    BoxShape shape = BoxShape.circle,
    BoxFit boxFit = BoxFit.fitHeight,
    Color? backgroundColor,
    double? size,
  }) => InkWell(
    onTap: onTap,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: shape,
        color: backgroundColor,
        image: networkUrl != null
            ? DecorationImage(fit: boxFit, image: NetworkImage(networkUrl))
            : assetUrl != null
            ? DecorationImage(fit: boxFit, image: AssetImage(assetUrl))
            : null,
      ),
    ),
  );

  static Widget icon({
    required IconData icon,
    required VoidCallback? onTap,
    Color color = MyAppColors.medBlue,
    Color? backgroundColor,
    double size = 32.0,
    double? padding,
  }) => InkWell(
    onTap: onTap,
    child: Container(
      width: size,
      height: size,
      padding: backgroundColor == null
          ? EdgeInsets.zero
          : EdgeInsets.all(padding ?? size * 0.20),
      decoration: BoxDecoration(shape: BoxShape.circle, color: backgroundColor),
      child: FittedBox(child: Icon(icon, color: color)),
    ),
  );

  static Widget outline({
    required VoidCallback onPressed,
    required String title,
    double? height,
    double? width,
    Color borderColor = MyAppColors.themeGrey,
    Color textColor = MyAppColors.themeGrey,
    Color fillColor = Colors.transparent,
    double textSize = 16,
    bool loading = false,
    String? loadingText,
  }) => InkWell(
    onTap: loading ? null : onPressed,
    child: Container(
      width: width,
      height: height ?? 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: loading
          ? loadingText == null
                ? _simpleLoading(color: textColor)
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MyTexts.simple(
                        fontSize: textSize,
                        text: loadingText,
                        color: textColor,
                      ),
                      const SizedBox(width: 16.0),
                      _simpleLoading(color: textColor),
                    ],
                  )
          : MyTexts.basic(title, color: textColor),
    ),
  );

  static Widget outlineSmall({
    required VoidCallback onPressed,
    required String title,
    double? height,
    double? width,
    Color borderColor = MyAppColors.themeGrey,
    Color textColor = MyAppColors.themeGrey,
    double textSize = 16,
    bool loading = false,
    String? loadingText,
  }) => InkWell(
    onTap: loading ? null : onPressed,
    child: Container(
      width: width,
      height: height ?? 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: loading
          ? loadingText == null
                ? _simpleLoading(color: textColor)
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      MyTexts.simple(
                        fontSize: 12,
                        text: loadingText,
                        color: textColor,
                      ),
                      const SizedBox(width: 16.0),
                      _simpleLoading(color: textColor),
                    ],
                  )
          : MyTexts.small(title, color: textColor),
    ),
  );

  static Widget _simpleLoading({Color? color}) => Center(
    child: CircularProgressIndicator(color: color ?? MyAppColors.primary),
  );
}
