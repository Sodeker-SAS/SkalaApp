import 'package:flutter_test/flutter_test.dart';
import 'package:skala/application/instalacion_referencia/cargar_referencias_obra.dart';
import 'package:skala/application/instalacion_referencia/cargar_unidades_referencia.dart';
import 'package:skala/domain/entities/architectural_reference.dart';

import 'fakes.dart';

ArchitecturalReference referencia(
  int? id, {
  int total = 4,
  int pend = 0,
  int proc = 0,
  int inst = 0,
}) => ArchitecturalReference(
  contractItemId: id,
  reference: id == null ? null : 'V-$id',
  series: null,
  location: null,
  orders: 1,
  total: total,
  received: pend + proc + inst,
  pendingInstall: pend,
  inProgress: proc,
  installed: inst,
);

void main() {
  test(
    'ordena por ubicación natural, luego OP y pieza; sin ubicación al final',
    () async {
      final repo = FakeInstalacionReferenciaRepository()
        ..units = [
          unidad(op: 'OP-2', pieza: 1, ubicacion: 'APTO 10'),
          unidad(op: 'OP-1', pieza: 2, ubicacion: null),
          unidad(op: 'OP-1', pieza: 1, ubicacion: 'APTO 2'),
          unidad(op: 'OP-1', pieza: 3, ubicacion: 'apto 2'),
        ];

      final unidades = await CargarUnidadesReferenciaUseCase(repo)(
        obraCode: 'OB-1',
        contractItemId: 10,
      );

      expect(unidades.map((u) => u.installationKey), [
        'OP-1-P1',
        'OP-1-P3',
        'OP-2-P1',
        'OP-1-P2',
      ]);
    },
  );

  test('filtra unidades por estado leído', () {
    final unidades = [
      unidad(pieza: 1),
      unidad(pieza: 2, porcentaje: 40, estado: 0),
      unidad(pieza: 3, porcentaje: 100, estado: 1),
      unidad(pieza: 4, recibida: false),
    ];
    final conteos = CargarUnidadesReferenciaUseCase.conteos(unidades);

    expect(conteos[FiltroUnidades.porInstalar], 1);
    expect(conteos[FiltroUnidades.enProceso], 1);
    expect(conteos[FiltroUnidades.instaladas], 1);
    expect(conteos[FiltroUnidades.noRecibidas], 1);
  });

  test('filtra referencias por estado', () {
    final refs = [
      referencia(1, pend: 2),
      referencia(2, proc: 1),
      referencia(3, total: 2, inst: 2),
      referencia(null),
    ];
    final conteos = CargarReferenciasObraUseCase.conteos(refs);

    expect(conteos[FiltroReferencias.todas], 4);
    expect(conteos[FiltroReferencias.porInstalar], 2);
    expect(conteos[FiltroReferencias.enProceso], 1);
    expect(conteos[FiltroReferencias.instaladas], 2);
    expect(
      CargarReferenciasObraUseCase.filtrar(
        refs,
        FiltroReferencias.instaladas,
      ).map((r) => r.contractItemId),
      [3],
    );
    expect(
      CargarReferenciasObraUseCase.buscar(refs, 'v-2').single.contractItemId,
      2,
    );
    expect(refs.last.displayName, 'Sin referencia');
  });
}
