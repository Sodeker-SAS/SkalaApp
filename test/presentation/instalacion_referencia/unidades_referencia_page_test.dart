import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skala/application/instalacion_referencia/cargar_unidades_referencia.dart';
import 'package:skala/application/instalacion_referencia/instalar_unidades_lote.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/logging/noop_logger.dart';
import 'package:skala/presentation/controller/unidades_referencia_controller.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidades_referencia_page.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidades_referencia_route_args.dart';

import '../../application/instalacion_referencia/fakes.dart';

void main() {
  setUpAll(() => registerAppLogger(NoopLogger()));

  testWidgets('seleccionar y abrir la hoja de instalación masiva', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final repo = FakeInstalacionReferenciaRepository()
      ..units = [
        unidad(pieza: 1, ubicacion: 'PISO 2 · APTO 201'),
        unidad(
          pieza: 2,
          ubicacion: 'PISO 2 · APTO 202',
          pasos: ['anclaje'],
          porcentaje: 20,
          estado: 1,
        ),
        unidad(pieza: 3, ubicacion: 'PISO 3 · APTO 301', recibida: false),
      ];
    final controller = UnidadesReferenciaController(
      CargarUnidadesReferenciaUseCase(repo),
      InstalarUnidadesLoteUseCase(repo),
      obraCode: 'OB-1',
      contractItemId: 10,
    );
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        home: UnidadesReferenciaPage(
          controller: controller,
          args: const UnidadesReferenciaRouteArgs(
            obraCode: 'OB-1',
            contractItemId: 10,
            title: 'V-1',
            subtitle: 'PRACTIKA',
          ),
        ),
      ),
    );

    expect(find.text('Por instalar (1)'), findsOneWidget);
    expect(find.text('En proceso (1)'), findsOneWidget);
    expect(find.textContaining('aún no se ha recibido'), findsOneWidget);
    expect(find.text('PISO 2 · APTO 201'), findsOneWidget);

    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(find.text('1 seleccionada'), findsOneWidget);

    await tester.tap(find.text('Registrar avance'));
    await tester.pumpAndSettle();
    expect(find.text('Registrar avance en 1 unidad'), findsOneWidget);

    await tester.tap(find.text('Instalación completa (5 pasos)'));
    await tester.pump();
    await tester.tap(find.text('Registrar en 1 unidad'));
    await tester.pumpAndSettle();

    expect(repo.sentBatches.single.steps.length, 5);
    expect(find.text('1 unidad con avance registrado.'), findsOneWidget);
  });
}
