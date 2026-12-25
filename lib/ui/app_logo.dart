import 'package:material_ui/material_ui.dart';

import '../core/context.dart';
import '../core/theme/tokens.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: context.l10n.logoLabel,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: CustomPaint(
        size: Size.square(size),
        painter: _LogoPainter(context.tokens),
      ),
    ),
  );
}

/// Drawn on a square of 88, as in `mark` of `docs/design/source/screens.mjs`.
class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.tokens);

  final AppTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 88);
    final background = Paint()..color = tokens.lime;
    final ink = Paint()..color = tokens.onLime;
    final track = Paint()..color = tokens.logoTrack;

    void bar(double x, double height, double width, Paint paint) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, 66 - height, width, height),
            Radius.circular(width / 2),
          ),
          paint,
        );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 88, 88),
        const Radius.circular(28),
      ),
      background,
    );
    bar(62, 26, 8, ink);
    bar(50, 38, 8, ink);
    bar(38, 18, 8, ink);
    bar(20, 36, 14, track);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(20, 52, 14, 14),
        bottomLeft: const Radius.circular(7),
        bottomRight: const Radius.circular(7),
      ),
      ink,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.tokens != tokens;
}
