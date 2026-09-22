import 'package:flutter/material.dart';
import 'package:skala/application/auth/iniciar_sesion.dart';
import 'package:skala/application/auth/obtener_sesion_guardada.dart';
import 'package:skala/application/push/link_push_user.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/auth/auth_session_store.dart';

class LoginController extends ChangeNotifier {
  LoginController(
    this._iniciarSesion,
    this._obtenerSesionGuardada,
    this._sessionStore,
    this._linkPushUser,
  );

  final IniciarSesionUseCase _iniciarSesion;
  final ObtenerSesionGuardadaUseCase _obtenerSesionGuardada;
  final AuthSessionStore _sessionStore;
  final LinkPushUserUseCase _linkPushUser;

  final TextEditingController usuarioController = TextEditingController();
  final TextEditingController contrasenaController = TextEditingController();

  bool ocultarContrasena = true;
  bool busy = false;
  bool hasErrorUsuario = false;
  bool hasErrorContrasena = false;
  String? errorMessage;

  void toggleContrasena() {
    ocultarContrasena = !ocultarContrasena;
    notifyListeners();
  }

  void clearErrors() {
    hasErrorUsuario = false;
    hasErrorContrasena = false;
    errorMessage = null;
    notifyListeners();
  }

  // Refactor: login async vía use case; la page solo navega si devuelve true.
  Future<bool> iniciarSesion() async {
    clearErrors();
    busy = true;
    notifyListeners();

    try {
      // Fix: si el token sigue vigente, no pedir otro al API.
      final guardada = await _obtenerSesionGuardada();
      if (guardada != null && guardada.estaVigente) {
        _sessionStore.setSesion(guardada);
        await _linkPushUser(guardada);
        AppLogger.instance.info(
          'Login omitido; token vigente hasta ${guardada.expiraEn}',
          tag: 'Auth',
        );
        return true;
      }

      final sesion = await _iniciarSesion(
        usuario: usuarioController.text,
        contrasena: contrasenaController.text,
      );
      await _linkPushUser(sesion);
      AppLogger.instance.info(
        'Login OK; token length=${sesion.token.length}, expira=${sesion.expiraEn}',
        tag: 'Auth',
      );
      return true;
    } on ValidationException catch (e) {
      errorMessage = ErrorMapper.toUserMessage(e);
      // Fix: contraseña vacía no se ponía roja si usuario también estaba vacío
      // (el use case solo lanza el primer error); marcar según contenido del campo.
      hasErrorUsuario = usuarioController.text.trim().isEmpty;
      hasErrorContrasena = contrasenaController.text.trim().isEmpty;
      return false;
    } on AppException catch (e, st) {
      AppLogger.instance.error(
        'Error en login',
        error: e,
        stackTrace: st,
        tag: 'Auth',
      );
      hasErrorUsuario = true;
      hasErrorContrasena = true;
      errorMessage = ErrorMapper.toUserMessage(e);
      return false;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error inesperado en login',
        error: e,
        stackTrace: st,
        tag: 'Auth',
      );
      errorMessage = ErrorMapper.fromObject(e);
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void limpiarCampos() {
    usuarioController.clear();
    contrasenaController.clear();
  }

  @override
  void dispose() {
    usuarioController.dispose();
    contrasenaController.dispose();
    super.dispose();
  }
}
