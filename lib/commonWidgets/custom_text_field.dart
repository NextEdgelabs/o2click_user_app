// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../colors.dart';
import 'text_widget.dart';

class CustomTextFieldWithLabel extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hintText;
  final TextInputType inputType;
  final TextInputAction inputAction;
  final int? minLines;
  final int? maxLength;
  final int? maxLines;
  final List<TextInputFormatter>? inputFormatter;
  final Function? onTap;
  final Function? onChanged;
  final Function? validator;
  final bool enabled;
  final Widget? widget;
  final TextCapitalization textCapitalization;
  final Widget? suffixIcon;
  final Widget? prefixIcon;
  final TextAlign textAlign;
  final double labelFS;
  final double hintFS;
  final BoxConstraints? suffixIconConstraints;
  final BoxConstraints? prefixIconConstraints;
  final bool optional;
  final Color labelColor;
  final Color hintColor;
  final Color? borderColor;
  final Color? textColor;
  final String? counterText;
  final String? initValue;
  final bool readOnly;

  const CustomTextFieldWithLabel({
    required this.label,
    this.controller,
    this.focusNode,
    this.minLines,
    this.maxLength,
    this.maxLines,
    required this.hintText,
    this.inputType = TextInputType.text,
    this.inputFormatter,
    this.onTap,
    this.onChanged,
    this.validator,
    this.inputAction = TextInputAction.done,
    this.enabled = true,
    this.widget,
    this.suffixIcon,
    this.suffixIconConstraints,
    this.prefixIconConstraints,
    this.prefixIcon,
    this.textAlign = TextAlign.start,
    this.textCapitalization = TextCapitalization.none,
    this.labelFS = 14,
    this.hintFS = 16,
    this.optional = false,
    this.labelColor = greyTextColor,
    this.borderColor,
    this.counterText = '',
    this.hintColor = placeholderColor,
    this.textColor = greyTextColor,
    this.initValue,
    this.readOnly = false,
  });

  textFormBorder(context) {
    return OutlineInputBorder(
      borderSide: BorderSide(
        color: borderColor ?? Theme.of(context).primaryColor,
      ),
      borderRadius: BorderRadius.circular(10),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double tS = MediaQuery.of(context).textScaleFactor;
    final double dW = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (label != '')
              Row(
                children: [
                  TextWidget(
                    title: label,
                    fontSize: labelFS,
                    color: labelColor,
                  ),
                  if (!optional)
                    TextWidget(
                      title: '*',
                      fontSize: labelFS,
                      color: redColor,
                    ),
                ],
              ),
            if (widget != null) widget!,
          ],
        ),
        if (label != '') SizedBox(height: dW * 0.025),
        TextFormField(
          controller: controller,
          initialValue: initValue,
          readOnly: readOnly,
          focusNode: focusNode,
          onTap: onTap != null ? () => onTap!() : null,
          inputFormatters: inputFormatter,
          textCapitalization: textCapitalization,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          enabled: enabled,
          textAlign: textAlign,
          style: Theme.of(context).textTheme.headline4!.copyWith(
                fontSize: tS * 16,
                letterSpacing: .3,
                color: textColor,
              ),
          cursorColor: Theme.of(context).primaryColor,
          decoration: InputDecoration(
            fillColor: lightPrimaryColor,
            filled: true,
            hintText: hintText,
            hintStyle: TextStyle(
              fontSize: tS * hintFS,
              letterSpacing: .3,
              fontWeight: FontWeight.w400,
              color: hintColor,
            ),
            contentPadding: EdgeInsets.symmetric(
              horizontal: dW * 0.045,
              vertical: dW * 0.04,
            ),
            border: textFormBorder(context),
            focusedBorder: textFormBorder(context),
            enabledBorder: textFormBorder(context),
            errorBorder: textFormBorder(context),
            disabledBorder: textFormBorder(context),
            focusedErrorBorder: textFormBorder(context),
            counterText: counterText,
            suffixIcon: suffixIcon,
            suffixIconConstraints: suffixIconConstraints,
            prefixIcon: prefixIcon,
            prefixIconConstraints: prefixIconConstraints,
          ),
          minLines: minLines,
          maxLength: maxLength,
          maxLines: maxLines,
          textInputAction: inputAction,
          keyboardType: inputType,
          onChanged: onChanged != null ? (value) => onChanged!(value) : null,
          validator: validator != null ? (value) => validator!(value) : null,
        ),
      ],
    );
  }
}
