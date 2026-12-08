import 'package:flutter_test/flutter_test.dart';
import 'package:skala/domain/services/pasos_instalacion_reglas.dart';

void main() {
  group('estadoDesdePorcentaje (igual que Skala: 0, 1, 2)', () {
    test('0 % es pendiente', () {
      expect(PasosInstalacionReglas.estadoDesdePorcentaje(0), 0);
    });

    test('entre 1 % y 99 % es en proceso', () {
      expect(PasosInstalacionReglas.estadoDesdePorcentaje(20), 1);
      expect(PasosInstalacionReglas.estadoDesdePorcentaje(80), 1);
    });

    test('100 % es instalada', () {
      expect(PasosInstalacionReglas.estadoDesdePorcentaje(100), 2);
    });
  });

  group('instalacionCerrada', () {
    test('2 cierra la instalación', () {
      expect(PasosInstalacionReglas.instalacionCerrada(2), isTrue);
    });

    test('1 con avance parcial no está cerrada', () {
      expect(
        PasosInstalacionReglas.instalacionCerrada(1, porcentajeEntero: 60),
        isFalse,
      );
    });

    test('1 con 100 % (dato de versiones anteriores) sí está cerrada', () {
      expect(
        PasosInstalacionReglas.instalacionCerrada(1, porcentajeEntero: 100),
        isTrue,
      );
    });

    test('0 y null no están cerradas', () {
      expect(PasosInstalacionReglas.instalacionCerrada(0), isFalse);
      expect(PasosInstalacionReglas.instalacionCerrada(null), isFalse);
    });
  });
}
