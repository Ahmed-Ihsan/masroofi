import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'circle_button.dart';

/// Opens a sheet from the bottom, above everything else. Its content scrolls
/// when it is too long, and stays above the keyboard.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: context.tokens.sheet,
  barrierColor: context.tokens.scrim,
  constraints: const BoxConstraints(maxWidth: 560),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
  ),
  clipBehavior: Clip.antiAlias,
  sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (context) => _SheetFrame(title: title, builder: builder),
);

class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.title, required this.builder});

  final String title;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 5,
            margin: const EdgeInsets.only(top: 14, bottom: 18),
            decoration: BoxDecoration(
              color: context.tokens.sheetHandle,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              spacing: 14,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title, style: appText(21, 32, FontWeight.w600)),
                  ),
                ),
                CircleButton(
                  'x',
                  context.l10n.close,
                  () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Builder(builder: builder),
            ),
          ),
        ],
      ),
    ),
  );
}
