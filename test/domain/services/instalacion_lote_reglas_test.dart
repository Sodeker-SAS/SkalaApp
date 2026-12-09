import 'package:flutter_test/flutter_test.dart';
import 'package:skala/domain/services/instalacion_lote_reglas.dart';
import 'package:skala/domain/services/pasos_instalacion_reglas.dart';

import '../../application/instalacion_referencia/fakes.dart';

void main() {
  test('suma pasos sin quitar los que ya tenía', () {
    final r = InstalacionLoteReglas.aplicar(
      unidad(porcentaje: 20, estado: 1, pasos: ['anclaje']),
      ['vidrio'],
    );

    expect(r.installationSteps, ['anclaje', 'vidrio']);
    expect(r.installationPercentage, 40);
    expect(r.installationStatus, 1);
  });

  test('el porcentaje no baja (40 % viejo sin pasos + un paso)', () {
    final r = InstalacionLoteReglas.aplicar(unidad(porcentaje: 40, estado: 0), [
      'sellos',
    ]);

    expect(r.installationPercentage, 40);
    expect(r.installationSteps, ['sellos']);
  });

  test('la instalación completa deja la unidad instalada (2)', () {
    final r = InstalacionLoteReglas.aplicar(
      unidad(),
      InstalacionLoteReglas.pasosCompletos,
    );

    expect(r.installationPercentage, 100);
    expect(r.installationStatus, 2);
    expect(r.isInstalled, isTrue);
  });

  test('estadoLeido igual que Skala', () {
    expect(PasosInstalacionReglas.estadoLeido(null, 0), 0);
    expect(PasosInstalacionReglas.estadoLeido(0, 40), 1);
    expect(PasosInstalacionReglas.estadoLeido(1, 100), 2);
    expect(PasosInstalacionReglas.estadoLeido(2, 100), 2);
  });
}
