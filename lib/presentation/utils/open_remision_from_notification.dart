import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_remision_page.dart';
import 'package:skala/presentation/utils/remision_from_push_data.dart';
import 'package:skala/domain/entities/user_role.dart';
import 'package:skala/presentation/utils/back_stack_navigation.dart';
import 'package:skala/presentation/utils/notification_route_stack.dart';
import 'package:skala/presentation/utils/remision_back_stack.dart';
import 'package:skala/presentation/widgets/buscando_remision_dialog.dart';

/// Fix: lista de notificaciones y push abierto comparten el mismo flujo:
/// buscar la remisión (obra + fecha reales) y abrir el detalle como desde el
/// listado. Si la búsqueda falla, se abre con lo que trae la notificación.
Future<void> openRemisionFromNotification({
  required GoRouter router,
  required Map<String, dynamic> data,
  BuildContext? loadingContext,
}) async {
  final fallback = remisionFromPushData(data);
  if (fallback == null) return;

  // Fix: la remisión de la notificación ya está abierta debajo de la lista
  // (o visible); solo se cierra la lista, sin buscar ni apilar otra igual.
  if (remisionCodeUnderNotifications(router) == fallback.codigoRemision) {
    popNotificationsList(router);
    return;
  }

  final navigator = loadingContext != null && loadingContext.mounted
      ? Navigator.of(loadingContext, rootNavigator: true)
      : null;
  if (navigator != null) {
    showDialog<void>(
      context: navigator.context,
      barrierDismissible: false,
      // Fix: alerta "Buscando remisión…" en vez de un spinner sin texto.
      builder: (_) => const BuscandoRemisionDialog(),
    );
  }

  final found = await createBuscarRemisionPorCodigoUseCase()(
    fallback.codigoRemision,
  );

  if (navigator != null && navigator.mounted) navigator.pop();

  // Fix: se reconstruye la navegación normal (Menú → … → Detalle) para que
  // "atrás" no salte al menú ni vuelva a la lista de notificaciones.
  await rebuildBackStack(
    router,
    remisionBackStack(
      isDriver: sesionActual()?.userRole == UserRole.driver,
      obra: found?.obra,
    ),
  );

  router.push(
    '/info_estructura',
    extra: found != null
        ? DetalleRemisionRouteArgs(remision: found.remision, obra: found.obra)
        : fallback,
  );
}
