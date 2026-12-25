import 'package:flutter/foundation.dart';

/// Reports an error that the user is told about in another way. [doing] ends
/// the sentence "The following was thrown…".
void reportError(Object error, StackTrace stack, String doing) =>
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'msrofy',
        context: ErrorDescription(doing),
      ),
    );
