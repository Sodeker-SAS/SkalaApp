import 'package:skala/core/error/app_exception.dart';

// Fix: textos amigables centralizados; controllers/pages no definen _friendlyErrorMessage local.
final class ErrorMapper {
  static String toUserMessage(AppException error) {
    return switch (error) {
      NetworkException _ => 'No fue posible conectar con el servidor.',
      AuthException _ => 'Tu sesión expiró. Inicia sesión nuevamente.',
      StorageException _ =>
        'Ocurrió un problema al acceder a los datos locales.',
      SyncException _ => 'No fue posible completar la sincronización.',
      ValidationException _ => error.message,
    };
  }

  /// Para catch genéricos en presentation.
  static String fromObject(Object error) {
    return switch (error) {
      AppException e => toUserMessage(e),
      _ => 'Ocurrió un error inesperado.',
    };
  }
}
