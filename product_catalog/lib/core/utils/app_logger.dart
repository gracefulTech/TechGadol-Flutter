import 'dart:developer' as developer;

abstract final class AppLogger {
  static void warning(String message, {Object? error}) {
    developer.log(
      message,
      name: 'ProductCatalog',
      level: 900,
      error: error,
    );
  }

  static void error(String message, {Object? error, StackTrace? stackTrace}) {
    developer.log(
      message,
      name: 'ProductCatalog',
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
