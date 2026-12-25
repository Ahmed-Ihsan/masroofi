import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/app_theme.dart';
import 'app_button.dart';

/// In place of the content of a page that cannot be read.
class LoadError extends StatelessWidget {
  const LoadError(this.onRetry, {super.key});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 40),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        Text(
          context.l10n.openFailedTitle,
          textAlign: TextAlign.center,
          style: appText(16, 26, FontWeight.w400, context.tokens.ink2),
        ),
        AppButton(context.l10n.retry, onRetry),
      ],
    ),
  );
}
