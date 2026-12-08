import 'package:flutter_test/flutter_test.dart';
import 'package:skala/application/instalacion_referencia/instalar_unidades_lote.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/instalacion_lote.dart';

import 'fakes.dart';

void main() {
  late FakeInstalacionReferenciaRepository repo;
  late InstalarUnidadesLoteUseCase useCase;

  setUp(() {
    repo = FakeInstalacionReferenciaRepository();
    useCase = InstalarUnidadesLoteUseCase(repo);
  });

  test('envía los pasos normalizados y sin unidades repetidas', () async {
    final resumen = await useCase(
      obraCode: ' OB-1 ',
      unidades: [unidad(pieza: 1), unidad(pieza: 2), unidad(pieza: 1)],
      pasos: ['Vidrio', 'anclaje'],
    );

    expect(resumen.sent, 2);
    expect(resumen.queued, 0);
    expect(repo.sentBatches.single.obraCode, 'OB-1');
    expect(repo.sentBatches.single.steps, ['anclaje', 'vidrio']);
    expect(repo.sentBatches.single.units.length, 2);
  });

  test('parte en envíos de 100', () async {
    final unidades = [for (var i = 1; i <= 230; i++) unidad(pieza: i)];

    final resumen = await useCase(
      obraCode: 'OB-1',
      unidades: unidades,
      pasos: ['anclaje'],
    );

    expect(repo.sentBatches.map((l) => l.units.length), [100, 100, 30]);
    expect(resumen.sent, 230);
  });

  test('cuenta las encoladas sin red', () async {
    repo.result = ResultadoInstalacionLote.encolado;

    final resumen = await useCase(
      obraCode: 'OB-1',
      unidades: [unidad()],
      pasos: ['anclaje'],
    );

    expect(resumen.queued, 1);
    expect(resumen.sent, 0);
  });

  test('rechaza unidades no recibidas o ya instaladas', () {
    expect(
      () => useCase(
        obraCode: 'OB-1',
        unidades: [unidad(recibida: false)],
        pasos: ['anclaje'],
      ),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => useCase(
        obraCode: 'OB-1',
        unidades: [unidad(porcentaje: 100, estado: 1)],
        pasos: ['anclaje'],
      ),
      throwsA(isA<ValidationException>()),
    );
    expect(repo.sentBatches, isEmpty);
  });

  test('rechaza pasos inválidos o vacíos', () {
    expect(
      () => useCase(obraCode: 'OB-1', unidades: [unidad()], pasos: ['pintura']),
      throwsA(isA<ValidationException>()),
    );
    expect(
      () => useCase(obraCode: 'OB-1', unidades: [unidad()], pasos: []),
      throwsA(isA<ValidationException>()),
    );
  });

  test('avisa qué unidades ya tienen alguno de los pasos', () {
    final avisos = useCase.avisos(
      [
        unidad(pieza: 1, pasos: ['anclaje']),
        unidad(pieza: 2),
      ],
      ['anclaje', 'aluminio'],
    );

    expect(avisos.length, 1);
    expect(avisos.single.unit.piece, 1);
    expect(avisos.single.repeatedSteps, ['anclaje']);
  });
}
