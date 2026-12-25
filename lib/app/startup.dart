import '../core/date_labels.dart';
import '../ui/app_icon.dart';

/// Loads what widgets need to be there from the first frame. Also run before
/// every test.
Future<void> initApp() => Future.wait([initDateLabels(), loadAppIcons()]);
