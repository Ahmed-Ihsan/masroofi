import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_icon.dart';

/// A search box. [hint] is also its name for screen readers.
class SearchField extends StatelessWidget {
  const SearchField({
    super.key,
    required this.hint,
    required this.controller,
    required this.onChanged,
    this.onSheet = false,
  });

  final String hint;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  /// Whether it is on a bottom sheet, which needs a background that stands out.
  final bool onSheet;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = appText(16, 24, FontWeight.w400, tokens.ink);
    return Semantics(
      label: hint,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: style,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          filled: true,
          fillColor: onSheet ? tokens.sheetField : tokens.s1,
          hoverColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
            gapPadding: 0,
          ),
          prefixIconConstraints: const BoxConstraints(),
          prefixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, end: 6),
            child: AppIcon(
              'search',
              size: 20,
              color: tokens.ink2,
              strokeWidth: 2,
            ),
          ),
          hint: ExcludeSemantics(
            child: Text(
              hint,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.copyWith(color: tokens.ink2),
            ),
          ),
        ),
      ),
    );
  }
}
