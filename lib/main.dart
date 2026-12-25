import 'package:material_ui/material_ui.dart';

import 'app/app_root.dart';
import 'app/startup.dart';
import 'core/theme/font_license.dart';
import 'data/db/database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicense();
  await initApp();

  Future<AppData?> open() => openAppData(AppDatabase.open);
  // Read before the first frame, so it has the saved language and theme.
  runApp(AppRoot(data: await open(), retry: open));
}
