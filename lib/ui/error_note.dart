import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';

/// Why the button under it did not work. A toast would cover that button.
class ErrorNote extends StatelessWidget {
  const ErrorNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: appText(14, 22, FontWeight.w400, context.tokens.danger),
    ),
  );
}
