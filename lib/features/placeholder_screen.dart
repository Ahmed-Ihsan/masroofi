import 'package:material_ui/material_ui.dart';

import '../ui/app_screen.dart';
import '../ui/page_header.dart';

/// Stands in for a page that is not built yet. Deleted with the last of them.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen(this.path, {super.key});

  final String path;

  @override
  Widget build(BuildContext context) => AppScreen(
    header: Navigator.canPop(context) ? SubHeader(path) : PageHeader(path, ''),
    slivers: const [],
  );
}
