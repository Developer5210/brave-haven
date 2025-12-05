import 'package:app/app/themes/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/themes/colors.dart';

class CustomTextField extends StatefulWidget {
  final double? height;
  final double? width;
  final TextEditingController? controller;
  final Color? fieldColor;
  final IconData? prefixIcon;
  final Color? prefixIconColor;
  final Widget? suffixIcon;
  final TextInputType? inputType;
  final TextInputAction? inputAction;
  final FocusNode? focusNode;
  final int? maxLine;
  final String hintText;
  final String? labelText;
  final String? errorText;
  final void Function(String)? onChanged;
  final String? Function(String?)? validator;
  final bool? readOnly;
  final Color? inputTextColor;
  final bool? obscureText;
  final void Function()? onComplete;
  final EdgeInsets? contentPadding;
  final double? fontSize;
  final dynamic textAlign;
  final Color? borderColor;
  final Color? hintColor;
  final double? radius;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final Function()? onTap;
  final bool? enableInteractiveSelection;
  final bool showCustomPrefixIcon;
  final dynamic customPrefixIcon;
  final bool? showHelperText;
  final bool? isAuth;
  final bool? isLocation;
  final bool? isBuyer;

  const CustomTextField({
    super.key,
    this.height,
    this.width,
    this.controller,
    this.fieldColor,
    this.prefixIcon,
    this.prefixIconColor,
    this.suffixIcon,
    this.inputType,
    this.maxLine,
    required this.hintText,
    this.labelText,
    this.errorText,
    this.onChanged,
    this.validator,
    this.readOnly,
    this.inputTextColor,
    this.inputAction,
    this.focusNode,
    this.obscureText,
    this.onComplete,
    this.contentPadding,
    this.fontSize,
    this.textAlign,
    this.borderColor,
    this.hintColor,
    this.radius,
    this.inputFormatters,
    this.maxLength,
    this.onTap,
    this.enableInteractiveSelection,
    this.showCustomPrefixIcon = false,
    this.customPrefixIcon,
    this.showHelperText = true,
    this.isAuth = false,
    this.isLocation = false,
    this.isBuyer,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _isObscured;

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText ?? false;
  }

  @override
  void didUpdateWidget(CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.obscureText != widget.obscureText) {
      _isObscured = widget.obscureText ?? false;
    }
  }

  void _toggleObscureText() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  Widget? _buildSuffixIcon() {
    // If password field (obscureText is true), show eye icon
    if (widget.obscureText == true) {
      return IconButton(
        icon: Icon(
          _isObscured ? Icons.visibility_off : Icons.visibility,
          color: MyAppColors.themeGrey,
          size: 20,
        ),
        onPressed: _toggleObscureText,
      );
    }

    // If custom suffix icon provided, use it
    if (widget.suffixIcon != null) {
      return widget.suffixIcon;
    }

    // If location field, show location icon
    if (widget.isLocation == true) {
      return Padding(
        padding: const EdgeInsets.only(right: 5),
        child: Container(
          height: 35,
          width: 50,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            color: MyAppColors.themeGrey,
          ),
          child: const Icon(Icons.location_on, color: MyAppColors.white),
        ),
      );
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: _isObscured,
      readOnly: widget.readOnly ?? false,
      controller: widget.controller,
      focusNode: widget.focusNode,
      onTapOutside: (_) {
        FocusScope.of(context).unfocus();
      },
      maxLines: widget.maxLine ?? 1,
      textInputAction: widget.inputAction,
      maxLength: widget.maxLength,
      autocorrect: true,
      textAlign: widget.textAlign ?? TextAlign.left,
      keyboardType: widget.inputType,
      inputFormatters: widget.inputFormatters,
      style: TextStyle(
        color: widget.inputTextColor ?? MyAppColors.themeText,
        fontSize: widget.fontSize ?? 12,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: widget.onTap ?? () {},
      enableInteractiveSelection: widget.enableInteractiveSelection ?? true,
      decoration: InputDecoration(
        counterText: '',
        fillColor:
            widget.fieldColor ??
            (widget.isAuth == true ? Colors.transparent : MyAppColors.white),
        filled: true,
        errorText: widget.errorText?.isEmpty ?? true ? null : widget.errorText,
        helperText: widget.showHelperText == true ? '' : null,
        prefixIcon: widget.showCustomPrefixIcon
            ? widget.customPrefixIcon
            : Icon(widget.prefixIcon, color: MyAppColors.themeGrey, size: 20),
        suffixIcon: _buildSuffixIcon(),
        hintText: widget.hintText,
        hintStyle: AppStyles.body2(
          color: widget.hintColor ?? MyAppColors.textHint,
        ),
        errorStyle: AppStyles.body3(color: MyAppColors.red),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.radius ?? 12),
          borderSide: const BorderSide(width: 1, color: MyAppColors.red),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.radius ?? 12),
          borderSide: const BorderSide(width: 1, color: MyAppColors.red),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.radius ?? 12),
          borderSide: BorderSide(
            width: 1,
            color: widget.borderColor ?? MyAppColors.themeBorder,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(widget.radius ?? 12),
          borderSide: BorderSide(
            width: 1,
            color: widget.borderColor ?? (MyAppColors.themeBorder),
          ),
        ),
      ),
      onChanged: widget.onChanged,
      validator: widget.validator,
      onEditingComplete: widget.onComplete,
    );
  }
}
