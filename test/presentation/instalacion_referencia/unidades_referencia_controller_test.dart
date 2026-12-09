import 'package:flutter_test/flutter_test.dart';
import 'package:skala/application/instalacion_referencia/cargar_unidades_referencia.dart';
import 'package:skala/application/instalacion_referencia/instalar_unidades_lote.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/logging/noop_logger.dart';
import 'package:skala/presentation/controller/unidades_referencia_controller.dart';

import '../../application/instalacion_referencia/fakes.dart';

void main() {
  setUpAll(() => registerAppLogger(NoopLogger()));

  late FakeInstalacionReferenciaRepository repo;

  UnidadesReferenciaController controller({String? preselected}) =>
      UnidadesReferenciaController(
        CargarUnidadesReferenciaUseCase(repo),
        InstalarUnidadesLoteUseCase(repo),
        obraCode: 'OB-1',
        contractItemId: 10,
        preselectedKey: preselected,
      );

  setUp(() {
    repo = FakeInstalacionReferenciaRepository()
      ..units = [
        unidad(pieza: 1),
        unidad(pieza: 2),
        unidad(
          pieza: 3,
          porcentaje: 40,
          estado: 1,
          pasos: ['anclaje', 'aluminio'],
        ),
        unidad(pieza: 4, porcentaje: 100, estado: 2),
        unidad(pieza: 5, recibida: false),
      ];
  });

  test('pestañas con conteos y aviso de no recibidas', () async {
    final c = controller();
    await c.load();

    expect(c.counts[FiltroUnidades.porInstalar], 2);
    expect(c.counts[FiltroUnidades.enProceso], 1);
    expect(c.counts[FiltroUnidades.instaladas], 1);
    expect(c.notReceived, 1);
    expect(c.visibleUnits.map((u) => u.piece), [1, 2]);
  });

  test('seleccionar todas solo toma las instalables de la pestaña', () async {
    final c = controller();
    await c.load();

    c.toggleAll();
    expect(c.selectedKeys, {'OP-1-P1', 'OP-1-P2'});
    expect(c.allSelected, isTrue);

    c.selectTab(FiltroUnidades.instaladas);
    expect(c.canSelectInTab, isFalse);
    c.toggle(repo.units[3]);
    expect(c.selectedKeys.length, 2);

    c.selectTab(FiltroUnidades.porInstalar);
    c.toggleAll();
    expect(c.selectedKeys, isEmpty);
  });

  test('el QR llega con su unidad seleccionada y en su pestaña', () async {
    final c = controller(preselected: 'OP-1-P3');
    await c.load();

    expect(c.tab, FiltroUnidades.enProceso);
    expect(c.selectedKeys, {'OP-1-P3'});
  });

  test('instalar envía las seleccionadas, limpia y recarga', () async {
    final c = controller();
    await c.load();
    c.toggle(repo.units[0]);
    c.toggle(repo.units[2]);

    expect(c.warnings(['anclaje']).single.unit.piece, 3);

    final message = await c.installSelected(['anclaje', 'vidrio']);

    expect(message, '2 unidades con avance registrado.');
    expect(repo.sentBatches.single.units.map((u) => u.piece), [1, 3]);
    expect(c.selectedKeys, isEmpty);
    expect(c.sending, isFalse);
  });
}
