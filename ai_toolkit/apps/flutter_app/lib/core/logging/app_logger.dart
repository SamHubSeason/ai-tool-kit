// Application logger.
import 'package:flutter/foundation.dart';

class AppLogger {
  void debug(String message) {
    if (kDebugMode) {
      print('[DEBUG] $message');
    }
  }

  void info(String message) {
    if (kDebugMode) {
      print('[INFO] $message');
    }
  }

  void warning(String message) {
    if (kDebugMode) {
      print('[WARNING] $message');
    }
  }

  void error(String message, [Object? error, StackTrace? stackTrace]) {
    if (kDebugMode) {
      print('[ERROR] $message');
      if (error != null) {
        print('Error: $error');
      }
      if (stackTrace != null) {
        print('Stack: $stackTrace');
      }
    }
  }
}

