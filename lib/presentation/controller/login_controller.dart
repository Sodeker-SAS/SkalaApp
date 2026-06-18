import 'package:flutter/material.dart';

class LoginController {
  final TextEditingController usuarioController = TextEditingController();
  final TextEditingController contrasenaController = TextEditingController();

  bool ocultarContrasena = true;
  bool hasErrorUsuario = false;
  bool hasErrorContrasena = false;

  void toggleContrasena() {
    ocultarContrasena = !ocultarContrasena;
  }

  /// Establece los errores de validación
  void setErrors({bool usuario = false, bool contrasena = false}) {
    hasErrorUsuario = usuario;
    hasErrorContrasena = contrasena;
  }

  /// Limpia los errores de validación
  void clearErrors() {
    hasErrorUsuario = false;
    hasErrorContrasena = false;
  }

  void limpiarCampos() {
    usuarioController.clear();
    contrasenaController.clear();
  }
}
