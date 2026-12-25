import 'package:material_ui/material_ui.dart';

import '../../core/context.dart';
import '../../core/theme/app_theme.dart';
import '../../ui/app_screen.dart';
import '../../ui/category_disk.dart';
import '../../ui/page_header.dart';

/// What is saved, where, and how it is deleted. Works offline.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AppScreen(
      gap: 24,
      header: SubHeader(l.privacy),
      slivers: [
        for (final child in [
          Text(l.privacyTitle, style: appText(22, 36, FontWeight.w600)),
          _Paragraph('phone', l.privacyKept, l.privacyKeptBody),
          _Paragraph('shield', l.privacyNever, l.privacyNeverBody),
          _Paragraph('trash', l.privacyDelete, l.privacyDeleteBody),
        ])
          SliverToBoxAdapter(child: child),
      ],
    );
  }
}

class _Paragraph extends StatelessWidget {
  const _Paragraph(this.icon, this.title, this.body);

  final String icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        IconDisk(
          icon: icon,
          color: tokens.accent,
          background: tokens.s2,
          size: 44,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: appText(17, 28, FontWeight.w600)),
              ),
              Text(body, style: appText(15, 26, FontWeight.w400, tokens.ink2)),
            ],
          ),
        ),
      ],
    );
  }
}
