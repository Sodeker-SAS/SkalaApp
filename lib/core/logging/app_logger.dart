import 'package:flutter/foundation.dart';
import 'package:skala/core/logging/noop_logger.dart';

// Refactor: contrato centralizado de logging; único punto con debugPrint es DebugAppLogger.
abstract class AppLogger {
  static AppLogger? _instance;

  static AppLogger get instance {
    final logger = _instance;
    if (logger == null) {
      throw StateError(
        'AppLogger no registrado. Llama a registerAppLogger() antes de usar AppLogger.instance.',
      );
    }
    return logger;
  }

  void info(String message, {String? tag});
  void warning(String message, {String? tag});
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  });
}

void registerAppLogger(AppLogger logger) {
  AppLogger._instance = logger;
}

AppLogger createAppLogger({bool debug = kDebugMode}) {
  return debug ? DebugAppLogger() : NoopLogger();
}

class DebugAppLogger implements AppLogger {
  @override
  void info(String message, {String? tag}) {
    debugPrint(_format('INFO', message, tag: tag));
  }

  @override
  void warning(String message, {String? tag}) {
    debugPrint(_format('WARNING', message, tag: tag));
  }

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {
    debugPrint(_format('ERROR', message, tag: tag));
    if (error != null) {
      debugPrint(_format('ERROR', error.toString(), tag: tag));
    }
    if (stackTrace != null) {
      debugPrint(_format('ERROR', stackTrace.toString(), tag: tag));
    }
  }

  String _format(String level, String message, {String? tag}) {
    final prefix = tag != null ? '[$tag] ' : '';
    return '$prefix$level: $message';
  }
}
