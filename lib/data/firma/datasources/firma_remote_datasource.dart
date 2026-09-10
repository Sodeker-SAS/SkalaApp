import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';

// Fix: POST /api/v1/remision/{codigoRemision}/firmas; el API exige exactamente
// una key por petición: firma_transportador o firma_recibe_obra.
class FirmaRemoteDatasource {
  FirmaRemoteDatasource({
    required AuthSessionStore sessionStore,
    http.Client? client,
  }) : _sessionStore = sessionStore,
       _client = client ?? http.Client();

  final AuthSessionStore _sessionStore;
  final http.Client _client;

  static String _bodyKey(TipoFirmaRemision tipo) => switch (tipo) {
    TipoFirmaRemision.transportadoPor => 'firma_transportador',
    TipoFirmaRemision.recibidoPor => 'firma_recibe_obra',
  };

  static String _fechaBodyKey(TipoFirmaRemision tipo) => switch (tipo) {
    TipoFirmaRemision.transportadoPor => 'fecha_firma_transportador',
    TipoFirmaRemision.recibidoPor => 'fecha_firma_recibe_obra',
  };

  static final _fechaFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  Future<void> enviarFirma({
    required String codigoRemision,
    required String firmaB64,
    required DateTime fecha,
    required TipoFirmaRemision tipo,
  }) async {
    final token = _sessionStore.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
    }

    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }

    final uri = Uri.parse('${AppEnv.hostApp}/api/v1/remision/$codigo/firmas');

    try {
      final response = await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          _bodyKey(tipo): firmaB64,
          _fechaBodyKey(tipo): _fechaFormat.format(fecha),
        }),
      );

      if (response.statusCode == 401) {
        throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
      }
      if (response.statusCode == 422) {
        throw ValidationException(_mensajeValidacion(response.body));
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NetworkException(
          'No se pudo enviar la firma (${response.statusCode})',
        );
      }
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error de red enviando firma',
        error: e,
        stackTrace: st,
        tag: 'Firma',
      );
      throw NetworkException(
        'No fue posible conectar con el servidor',
        cause: e,
      );
    }
  }

  // Fix: el API responde {"message": "..."} en errores de validación (422).
  static String _mensajeValidacion(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } catch (_) {
      // Cuerpo no era JSON válido; se usa el mensaje genérico de abajo.
    }
    return 'Error de validación al enviar la firma';
  }
}
