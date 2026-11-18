import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/domain/entities/credenciales.dart';
import 'package:skala/domain/entities/sesion.dart';

class AuthRemoteDatasource {
  AuthRemoteDatasource({ApiClient? apiClient})
    : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  // Fix: backend aún no tiene usuarios reales con rol instalador; se fuerza
  // temporalmente para este correo hasta que exista uno en el backend.
  static const _emailInstaladorForzado = 'sodeker@sodeker.com';

  Future<Sesion> iniciarSesion(Credenciales credenciales) async {
    // Fix: login no requiere token y su 401 es credencial inválida (mensaje
    // sale del body), por eso no usa ApiClient.ensureAuthorized aquí.
    final loginResult = await _apiClient.send(
      request: () => _apiClient.post(
        _apiClient.resolve('/api/v1/auth/login'),
        body: {
          'email': credenciales.usuario,
          'password': credenciales.contrasena,
        },
      ),
      logTag: 'Auth',
      logMessage: 'Error de red en login',
      onResponse: (response) {
        final decoded = _decodeMap(response.body);

        if (response.statusCode == 401 || response.statusCode == 422) {
          AppLogger.instance.warning(
            'Login rechazado status=${response.statusCode} body=${response.body}',
            tag: 'Auth',
          );
          throw AuthException(_mensajeAuth(decoded));
        }

        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw NetworkException('Login falló (${response.statusCode})');
        }

        if (decoded == null) {
          throw const NetworkException('Respuesta de login inválida');
        }

        final data = decoded['data'];
        if (data is! Map<String, dynamic>) {
          throw const NetworkException('Respuesta de login sin data');
        }

        final token = data['token']?.toString() ?? '';
        if (token.isEmpty) {
          throw const AuthException('El servidor no devolvió token');
        }

        final expiraRaw = data['expira_en']?.toString();
        final vigencia = data['vigencia_minutos'];

        return (
          token: token,
          expiraEn: expiraRaw != null ? DateTime.tryParse(expiraRaw) : null,
          vigenciaMinutos: vigencia is int
              ? vigencia
              : int.tryParse(vigencia?.toString() ?? ''),
        );
      },
    );

    // Fix: identificación/rol/nombre siempre vienen de /auth/usuario, nunca
    // se improvisan a partir de las credenciales tecleadas.
    final usuarioActual = await _obtenerUsuarioActual(loginResult.token);

    return Sesion(
      usuario: credenciales.usuario,
      token: loginResult.token,
      nombre: usuarioActual.nombre,
      rol: _resolverRol(credenciales.usuario, usuarioActual.rol),
      identificacion: usuarioActual.identificacion,
      expiraEn: loginResult.expiraEn,
      vigenciaMinutos: loginResult.vigenciaMinutos,
    );
  }

  String _resolverRol(String emailLogin, String rolBackend) {
    if (emailLogin.trim().toLowerCase() == _emailInstaladorForzado) {
      return 'instalador';
    }
    return rolBackend;
  }

  Future<({String identificacion, String nombre, String rol})>
  _obtenerUsuarioActual(String token) {
    return _apiClient.send(
      request: () => _apiClient.get(
        _apiClient.resolve('/api/v1/auth/usuario'),
        token: token,
      ),
      logTag: 'Auth',
      logMessage: 'Error de red obteniendo datos del usuario',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);

        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw NetworkException(
            'No fue posible obtener los datos del usuario (${response.statusCode})',
          );
        }

        final decoded = _decodeMap(response.body);
        final data = decoded?['data'];
        if (data is! Map<String, dynamic>) {
          throw const NetworkException('Respuesta de usuario sin data');
        }

        return (
          identificacion: data['identificacion']?.toString() ?? '',
          nombre: data['nombre']?.toString() ?? '',
          rol: data['rol']?.toString() ?? '',
        );
      },
    );
  }

  Map<String, dynamic>? _decodeMap(String body) {
    try {
      final decoded = jsonDecode(body);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  // Fix: preferir message del API; fallback amigable.
  String _mensajeAuth(Map<String, dynamic>? decoded) {
    final message = decoded?['message']?.toString().trim();
    if (message != null && message.isNotEmpty) return message;
    return 'Usuario o contraseña incorrecta';
  }
}
