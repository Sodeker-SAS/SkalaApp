import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skala/application/obras/cargar_obras.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/logging/noop_logger.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/repositories/obra_repository.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_filtro_boton_page.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_obras_page.dart';

class _FakeObraRepository implements ObraRepository {
  @override
  Future<List<Obra>> fetchObras() async => [
    Obra(
      nombreobra: 'Proyecto Lumina',
      fechaCreacion: DateTime(2026, 3, 14),
      direccion: 'Calle 1',
      referencia: '1020092',
      estado: 'RADICADO',
    ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() => registerAppLogger(NoopLogger()));

  testWidgets(
    'los filtros van en ejecución, finalizado, demás y TODAS al final',
    (tester) async {
      final controller = ListaObrasController(
        CargarObrasUseCase(_FakeObraRepository()),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(home: ListaObrasPage(controller: controller)),
      );
      await tester.pumpAndSettle();

      final etiquetas = [
        'EN EJECUCIÓN',
        'FINALIZADO',
        'CREADO',
        'ANULADO',
        'TODAS',
      ];
      final posiciones = [
        for (final etiqueta in etiquetas)
          tester
              .getTopLeft(
                find.descendant(
                  of: find.byType(Filtroboton),
                  matching: find.text(etiqueta),
                ),
              )
              .dx,
      ];

      for (var i = 1; i < posiciones.length; i++) {
        expect(
          posiciones[i],
          greaterThan(posiciones[i - 1]),
          reason: etiquetas[i],
        );
      }
    },
  );

  for (final escala in [1.0, 1.4]) {
    testWidgets('la primera obra queda bajo los filtros (fuente x$escala)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final controller = ListaObrasController(
        CargarObrasUseCase(_FakeObraRepository()),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(escala)),
            child: child!,
          ),
          home: ListaObrasPage(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      final filtrosAbajo = tester.getBottomLeft(find.byType(Filtroboton)).dy;
      final obraArriba = tester.getTopLeft(find.text('PROYECTO LUMINA')).dy;

      expect(obraArriba, greaterThan(filtrosAbajo));
      expect(tester.takeException(), isNull);
    });
  }
}
