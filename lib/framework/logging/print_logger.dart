import 'package:flutter/foundation.dart';

import '../../application/ports/i_logger.dart';

/// Adaptador de [ILogger] para desarrollo: escribe en consola solo en modo
/// debug (kDebugMode); en release es silencioso.
class PrintLogger implements ILogger {
  @override
  void info(String message) {
    if (kDebugMode) debugPrint('[INFO] $message');
  }

  @override
  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      debugPrint('[ERROR] $message${error != null ? ' — $error' : ''}');
    }
  }
}
