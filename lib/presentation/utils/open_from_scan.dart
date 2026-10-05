import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/user_role.dart';
import 'package:skala/presentation/utils/back_stack_navigation.dart';
import 'package:skala/presentation/utils/remision_back_stack.dart';

/// Fix: tras escanear se hacía pushReplacement sobre el menú y "atrás"
/// saltaba al menú; ahora se reconstruye la navegación normal de la obra de
/// la pieza (Menú → Obras → Obra en [tab]) y luego se abre [location].
Future<void> openFromScan(
  BuildContext context, {
  required PiezaObra piece,
  required ObraTab tab,
  required String location,
  required Object extra,
}) async {
  // Fix: el router se toma antes del await; la página del escáner se cierra
  // al reconstruir la pila y su context deja de ser válido.
  final router = GoRouter.of(context);
  final obra = await createBuscarObraPorCodigoUseCase()(piece.obraCode);
  await rebuildBackStack(
    router,
    remisionBackStack(
      isDriver: sesionActual()?.userRole == UserRole.driver,
      obra: obra,
      tab: tab,
    ),
  );
  unawaited(router.push(location, extra: extra));
}
