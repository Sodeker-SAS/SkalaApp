import 'package:go_router/go_router.dart';

// Fix: con push, currentConfiguration.uri sigue siendo la ruta de abajo
// (p.ej. /menu); la visible es la última de la pila. Vacía mientras el
// redirect async del arranque no termina.
String visibleRoutePath(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  final last = config.isNotEmpty ? config.last : null;
  return (last is ImperativeRouteMatch ? last.matches.uri : config.uri).path;
}
