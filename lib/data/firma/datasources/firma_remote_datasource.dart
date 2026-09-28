import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';

// Fix: POST /api/v1/remision/{codigoRemision}/firmas; el API exige exactamente
// una key por petición: firma_transportador o firma_recibe_obra.
class FirmaRemoteDatasource {
  FirmaRemoteDatasource({
    required AuthSessionStore sessionStore,
    required EnsureRemoteSession ensureRemoteSession,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _ensureRemoteSession = ensureRemoteSession,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final EnsureRemoteSession _ensureRemoteSession;
  final ApiClient _apiClient;

  static String _bodyKey(TipoFirmaRemision tipo) => switch (tipo) {
    TipoFirmaRemision.transportadoPor => 'firma_transportador',
    TipoFirmaRemision.recibidoPor => 'firma_recibe_obra',
  };

  static String _fechaBodyKey(TipoFirmaRemision tipo) => switch (tipo) {
    TipoFirmaRemision.transportadoPor => 'fecha_firma_transportador',
    TipoFirmaRemision.recibidoPor => 'fecha_firma_recibe_obra',
  };

  // Fix: la observación del tab DETALLES es del instalador y viaja con
  // firma_recibe_obra; la del transportador se conserva con su firma.
  static String _observacionBodyKey(TipoFirmaRemision tipo) => switch (tipo) {
    TipoFirmaRemision.transportadoPor => 'observacion_transportador',
    TipoFirmaRemision.recibidoPor => 'observacion_recibe_obra',
  };

  static final _fechaFormat = DateFormat('yyyy-MM-dd HH:mm:ss');

  Future<void> enviarFirma({
    required String codigoRemision,
    required String firmaB64,
    required DateTime fecha,
    required TipoFirmaRemision tipo,
    String observacion = '',
  }) async {
    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }

    final uri = _apiClient.resolve('/api/v1/remision/$codigo/firmas');

    final body = <String, dynamic>{
      _bodyKey(tipo): firmaB64,
      _fechaBodyKey(tipo): _fechaFormat.format(fecha),
      if (observacion.trim().isNotEmpty)
        _observacionBodyKey(tipo): observacion.trim(),
    };

    Future<void> intentarEnvio(String token) => _apiClient.send(
      request: () => _apiClient.post(
        uri,
        token: token,
        body: body,
      ),
      logTag: 'Firma',
      logMessage: 'Error de red enviando firma',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);
        if (response.statusCode == 422) {
          throw ValidationException(_mensajeValidacion(response.body));
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw NetworkException(
            'No se pudo enviar la firma (${response.statusCode})',
          );
        }
      },
    );

    try {
      await intentarEnvio(ApiClient.requireToken(_sessionStore));
    } on AuthException {
      // Fix: 401 con token "vigente" localmente → el backend invalidó la
      // sesión (p.ej. se limpió la DB); reautenticar y reintentar una sola
      // vez antes de dejar que la firma quede pendiente para el próximo flush.
      final renovado = await _ensureRemoteSession.forzarRenovacion();
      if (!renovado) rethrow;
      await intentarEnvio(ApiClient.requireToken(_sessionStore));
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
