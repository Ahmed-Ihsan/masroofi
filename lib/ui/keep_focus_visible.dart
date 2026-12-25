import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Scrolls what gets the focus from a keyboard out from behind something that
/// covers the end of the vertical scroll view in [child].
///
/// Flutter scrolls it only to the edge of the scroll view.
class KeepFocusVisible extends StatefulWidget {
  const KeepFocusVisible({
    super.key,
    required this.covered,
    required this.child,
  });

  /// The height that is covered.
  final double covered;
  final Widget child;

  @override
  State<KeepFocusVisible> createState() => _KeepFocusVisibleState();
}

class _KeepFocusVisibleState extends State<KeepFocusVisible> {
  FocusNode? _last;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocusChange);
    super.dispose();
  }

  void _onFocusChange() {
    final node = FocusManager.instance.primaryFocus;
    if (node == _last) return;
    _last = node;
    // A touch is on something that can be seen already.
    if (FocusManager.instance.highlightMode == FocusHighlightMode.touch) return;
    final focused = node?.context;
    if (focused == null ||
        focused.findAncestorStateOfType<_KeepFocusVisibleState>() != this) {
      return;
    }
    final position = Scrollable.maybeOf(focused, axis: Axis.vertical)?.position;
    final object = focused.findRenderObject();
    if (position == null || object == null || !object.attached) return;

    final viewport = RenderAbstractViewport.of(object);
    final atStart = viewport.getOffsetToReveal(object, 0).offset;
    final aboveCover =
        viewport.getOffsetToReveal(object, 1).offset + widget.covered;
    // Something too tall to fit is shown from its start.
    final target = aboveCover
        .clamp(double.negativeInfinity, atStart)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (position.pixels < target) position.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
