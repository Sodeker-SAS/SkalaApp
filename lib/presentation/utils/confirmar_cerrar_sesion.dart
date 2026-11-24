import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/error/error_mapper.dart';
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

  // Fix: el logout puede rechazarse (envíos pendientes); antes cualquier
  // excepción escapaba sin aviso. Si falla no se navega a /login: la sesión
  // sigue abierta y el usuario ve el motivo.
  try {
    await onCerrarSesion();
  } catch (e) {
    if (!context.mounted) return;
    await AppAlertDialog.showMensaje(
      context: context,
      titulo: 'No se puede cerrar sesión',
      mensaje: ErrorMapper.fromObject(e),
    );
    return;
  }
  if (context.mounted) {
    context.go('/login');
  }
}
