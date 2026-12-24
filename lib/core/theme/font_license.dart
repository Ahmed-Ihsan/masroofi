import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Adds the bundled font's license to the app's license page.
void registerFontLicense() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['IBM Plex Sans Arabic'], text);
  });
}
