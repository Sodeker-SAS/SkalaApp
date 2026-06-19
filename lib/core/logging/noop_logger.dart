import 'package:skala/core/logging/app_logger.dart';

// Refactor: implementación vacía del contrato AppLogger para tests y builds sin ruido en consola.
class NoopLogger implements AppLogger {
  @override
  void info(String message, {String? tag}) {}

  @override
  void warning(String message, {String? tag}) {}

  @override
  void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String? tag,
  }) {}
}
