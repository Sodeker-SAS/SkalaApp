import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/presentation/utils/remision_back_stack.dart';
import 'package:skala/presentation/utils/visible_route_path.dart';

// Fix: reconstrucción de la pila de navegación normal (Menú → … → pantalla)
// compartida por notificaciones y escáner; antes "atrás" saltaba al menú.

const _rootPath = '/menu';
const _navigationTimeout = Duration(seconds: 3);

/// Deja el menú como raíz y apila [entries] en orden, esperando cada una.
Future<void> rebuildBackStack(
  GoRouter router,
  List<BackStackEntry> entries,
) async {
  _popToRoot(router);
  await _goAndWait(router, _rootPath);
  for (final entry in entries) {
    await _pushAndWait(router, entry.location, extra: entry.extra);
  }
}

void _popToRoot(GoRouter router) {
  while (router.canPop()) {
    router.pop();
  }
}

Future<void> _goAndWait(GoRouter router, String location) {
  if (visibleRoutePath(router) == location) return Future.value();
  return _navigateAndWait(router, location, () => router.go(location));
}

/// Fix: go_router resuelve cada push de forma asíncrona (redirect async); si
/// se encadenan sin esperar, cada uno toma la pila vieja como base y se
/// pierden pantallas.
Future<void> _pushAndWait(GoRouter router, String location, {Object? extra}) {
  return _navigateAndWait(
    router,
    location,
    () => unawaited(router.push(location, extra: extra)),
  );
}

Future<void> _navigateAndWait(
  GoRouter router,
  String location,
  void Function() navigate,
) async {
  // Fix: la ruta visible no incluye la query (?tab=…); se compara solo el path.
  final targetPath = Uri.parse(location).path;
  final delegate = router.routerDelegate;
  final arrived = Completer<void>();
  void onChange() {
    if (!arrived.isCompleted && visibleRoutePath(router) == targetPath) {
      arrived.complete();
    }
  }

  delegate.addListener(onChange);
  try {
    navigate();
    await arrived.future.timeout(_navigationTimeout);
  } on TimeoutException {
    AppLogger.instance.warning(
      'Navegación a $location no confirmada a tiempo',
      tag: 'BackStackNav',
    );
  } finally {
    delegate.removeListener(onChange);
  }
}
