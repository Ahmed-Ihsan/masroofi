import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';

/// A text field with its label above it.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
    this.onSubmitted,
    this.hint,
    this.helper,
    this.error,
    this.suffix,
    this.style,
    this.textDirection,
    this.textAlign = TextAlign.start,
    this.keyboardType,
    this.inputFormatters,
    this.onSheet = false,
    this.autofocus = false,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  /// Called by the "done" key of the keyboard.
  final ValueChanged<String>? onSubmitted;

  /// Shown in the field while it is empty.
  final String? hint;

  /// A line under the field. [error] takes its place.
  final String? helper;
  final String? error;

  /// A short text at the end of the field, such as a currency.
  final String? suffix;
  final TextStyle? style;

  /// The direction of the typed text, when not that of the page.
  final TextDirection? textDirection;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  /// Whether it is on a bottom sheet, which needs a background that stands out.
  final bool onSheet;
  final bool autofocus;

  /// It grows with its text up to this height.
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final note = error ?? helper;
    final style = this.style ?? appText(17, 24, FontWeight.w500, tokens.ink);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Text(label, style: appText(14, 22, FontWeight.w400, tokens.ink2)),
          TextField(
            controller: controller,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: style,
            textDirection: textDirection,
            textAlign: textAlign,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            autofocus: autofocus,
            minLines: 1,
            maxLines: maxLines,
            decoration: InputDecoration(
              filled: true,
              fillColor: onSheet ? tokens.sheetField : tokens.s1,
              hoverColor: Colors.transparent,
              hintText: hint,
              hintStyle: style.copyWith(color: tokens.ink2),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
                gapPadding: 0,
              ),
              suffixIconConstraints: const BoxConstraints(),
              suffixIcon: switch (suffix) {
                null => null,
                final suffix => Padding(
                  padding: const EdgeInsetsDirectional.only(end: 18),
                  child: Text(
                    suffix,
                    style: appText(15, 24, FontWeight.w400, tokens.ink2),
                  ),
                ),
              },
            ),
          ),
          if (note != null)
            Text(
              note,
              style: appText(
                13,
                20,
                FontWeight.w400,
                error == null ? tokens.ink2 : tokens.danger,
              ),
            ),
        ],
      ),
    );
  }
}
