import 'package:go_router/go_router.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_remision_page.dart';
import 'package:skala/presentation/utils/visible_route_path.dart';

// Fix: manejo de la pila al abrir una notificación, fuera del flujo de
// búsqueda (open_remision_from_notification) para una responsabilidad por archivo.

const _listPath = '/lista_notificaciones';
const _remisionPath = '/info_estructura';

/// Código de la remisión abierta justo debajo de la lista de notificaciones
/// (o la visible si la lista no está abierta); null si no es una remisión.
String? remisionCodeUnderNotifications(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  for (final match in config.matches.reversed) {
    final String path;
    final Object? extra;
    if (match is ImperativeRouteMatch) {
      path = match.matches.uri.path;
      extra = match.matches.extra;
    } else {
      path = match.matchedLocation;
      extra = config.extra;
    }
    if (path == _listPath) continue;
    if (path != _remisionPath) return null;
    return switch (extra) {
      DetalleRemisionRouteArgs(:final remision) =>
        remision.codigoRemision.trim(),
      Remision(:final codigoRemision) => codigoRemision.trim(),
      _ => null,
    };
  }
  return null;
}

/// Fix: cierra las listas de notificaciones de arriba (vuelve a la remisión).
void popNotificationsList(GoRouter router) {
  while (router.canPop() && visibleRoutePath(router) == _listPath) {
    router.pop();
  }
}
