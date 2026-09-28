import 'package:flutter/material.dart';
import 'package:skala/application/auth/iniciar_sesion.dart';
import 'package:skala/application/auth/reutilizar_sesion_vigente.dart';
import 'package:skala/application/push/link_push_user.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';

class LoginController extends ChangeNotifier {
  LoginController(
    this._iniciarSesion,
    this._reuseValidSession,
    this._linkPushUser,
  );

  final IniciarSesionUseCase _iniciarSesion;
  final ReutilizarSesionVigenteUseCase _reuseValidSession;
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
      final reused = await _reuseValidSession();
      if (reused != null) {
        await _linkPushUser(reused);
        AppLogger.instance.info(
          'Login omitido; token vigente hasta ${reused.expiraEn}',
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
