import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';

// Fix: compartido entre MenuPage (ícono superior) y MenuDrawer ("Salir").
Future<void> confirmarCerrarSesion(
  BuildContext context,
  Future<void> Function() onCerrarSesion,
) async {
  final confirmado = await AppAlertDialog.showConfirmacion(
    context: context,
    titulo: '¿Cerrar sesión?',
    mensaje: '¿Desea cerrar sesión?',
    cancelarTexto: 'Cancelar',
    confirmarTexto: 'Cerrar sesión',
    iconAsset: 'assets/icons/alerta.svg',
  );
  if (!context.mounted) return;
  if (confirmado != true) return;

  await onCerrarSesion();
  if (context.mounted) {
    context.go('/login');
  }
}
