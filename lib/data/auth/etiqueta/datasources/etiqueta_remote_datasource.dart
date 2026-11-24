import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/auth/etiqueta/mappers/etiqueta_mapper.dart';
import 'package:skala/domain/entities/etiqueta.dart';

/// Fix: GET /api/v1/etiqueta/{codigo} para el escáner de piezas.
class EtiquetaRemoteDatasource {
  EtiquetaRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  // Fix: cada petición renueva el token si venció y reintenta una vez ante
  // 401 (AuthorizedRequest); antes iba con el token tal cual estuviera.
  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  Future<Etiqueta> fetchByCode(String code) async {
    final codigo = code.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de etiqueta vacío');
    }

    final encoded = Uri.encodeComponent(codigo);
    final uri = _apiClient.resolve('/api/v1/etiqueta/$encoded');

    return _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.get(uri, token: token),
        logTag: 'Etiqueta',
        logMessage: 'Error de red consultando etiqueta',
        onResponse: (response) {
          ApiClient.ensureAuthorized(response);
          if (response.statusCode == 404) {
            throw const ValidationException('Etiqueta no encontrada');
          }
          if (response.statusCode < 200 || response.statusCode >= 300) {
            throw NetworkException(
              'No se pudo consultar la etiqueta (${response.statusCode})',
            );
          }

          final decoded = jsonDecode(response.body);
          if (decoded is! Map<String, dynamic>) {
            throw const NetworkException('Respuesta de etiqueta inválida');
          }

          final data = decoded['data'];
          if (data is! Map) {
            throw const NetworkException('Respuesta de etiqueta sin data');
          }

          return EtiquetaMapper.fromData(Map<String, dynamic>.from(data));
        },
      ),
    );
  }

  // Fix: doc API — POST /etiqueta/{codigo}/porcentaje-instalacion con 0–100.
  Future<void> actualizarPorcentajeInstalacion({
    required String codigo,
    required double porcentaje,
  }) async {
    final code = codigo.trim();
    if (code.isEmpty) {
      throw const ValidationException('Código de etiqueta vacío');
    }

    final encoded = Uri.encodeComponent(code);
    final uri = _apiClient.resolve(
      '/api/v1/etiqueta/$encoded/porcentaje-instalacion',
    );

    await _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.post(
          uri,
          token: token,
          body: {'porcentaje_instalacion': porcentaje},
        ),
        logTag: 'Etiqueta',
        logMessage: 'Error de red enviando porcentaje de instalación',
        onResponse: (response) {
          ApiClient.ensureAuthorized(response);
          if (response.statusCode == 404) {
            throw const ValidationException('Etiqueta no encontrada');
          }
          if (response.statusCode == 422) {
            throw ValidationException(_mensajeValidacion(response.body));
          }
          if (response.statusCode < 200 || response.statusCode >= 300) {
            throw NetworkException(
              'No se pudo enviar el porcentaje (${response.statusCode})',
            );
          }
        },
      ),
    );
  }

  static String _mensajeValidacion(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } catch (_) {
      // Cuerpo no era JSON válido; mensaje genérico abajo.
    }
    return 'Error de validación al enviar el porcentaje';
  }
}
