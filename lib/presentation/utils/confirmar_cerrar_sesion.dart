import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';

// Fix: compartido entre MenuPage (ícono superior) y MenuDrawer ("Salir").
Future<void> confirmarCerrarSesion(
  BuildContext context,
  Future<void> Function() onCerrarSesion, {
  VoidCallback? onCancelar,
}) async {
  final confirmado = await AppAlertDialog.showConfirmacion(
    context: context,
    titulo: '¿Cerrar sesión?',
    mensaje: '¿Desea cerrar sesión?',
    cancelarTexto: 'Cancelar',
    confirmarTexto: 'Cerrar sesión',
    iconAsset: 'assets/icons/alerta.svg',
    // Fix: si el caller es el Drawer, cierra el drawer solo al cancelar; al
    // confirmar no se toca el drawer aquí (context.go lo reemplaza igual),
    // así el context sigue montado hasta que termina onCerrarSesion().
    onCancelExtra: onCancelar,
  );
  if (!context.mounted) return;
  if (confirmado != true) return;

  await onCerrarSesion();
  if (context.mounted) {
    context.go('/login');
  }
}
