import 'package:flutter_test/flutter_test.dart';
import 'package:skala/application/obras/cargar_obras.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/logging/noop_logger.dart';
import 'package:skala/domain/entities/estado_obra.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/repositories/obra_repository.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';

class _FakeObraRepository implements ObraRepository {
  _FakeObraRepository(this.obras);

  final List<Obra> obras;

  @override
  Future<List<Obra>> fetchObras() async => obras;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Obra _obra(String referencia, String estado, {int remisiones = 0}) => Obra(
  nombreobra: 'Obra $referencia',
  fechaCreacion: DateTime(2026, 3, 14),
  direccion: 'Calle 1',
  referencia: referencia,
  estado: estado,
  totalRemisiones: remisiones,
);

void main() {
  setUpAll(() => registerAppLogger(NoopLogger()));

  late ListaObrasController controller;

  setUp(() async {
    controller = ListaObrasController(
      CargarObrasUseCase(
        _FakeObraRepository([
          _obra('R-SIN-REMISIONES', 'RADICADO'),
          _obra('R-CON-REMISIONES', 'RADICADO', remisiones: 3),
          _obra('C-1', 'CREADO'),
          _obra('F-1', 'FINALIZADO', remisiones: 2),
          _obra('A-1', 'ANULADO'),
        ]),
      ),
    );
    await controller.cargarObras();
  });

  tearDown(() => controller.dispose());

  List<String> referencias() =>
      controller.obrasFiltradas.map((obra) => obra.referencia).toList();

  test('al entrar lista todas las radicadas, tengan o no remisiones', () {
    expect(controller.estadoSeleccionado, EstadoObra.radicado);
    expect(referencias(), ['R-SIN-REMISIONES', 'R-CON-REMISIONES']);
  });

  test('filtra por cada estado', () {
    controller.setEstadosSeleccionados(EstadoObra.finalizado);
    expect(referencias(), ['F-1']);

    controller.setEstadosSeleccionados(EstadoObra.creado);
    expect(referencias(), ['C-1']);

    controller.setEstadosSeleccionados(EstadoObra.anulado);
    expect(referencias(), ['A-1']);
  });

  test('TODAS quita el filtro de estado', () {
    controller.setEstadosSeleccionados(null);
    expect(controller.estadoSeleccionado, isNull);
    expect(referencias(), hasLength(5));
  });

  test('la búsqueda se aplica dentro del estado elegido', () {
    controller.buscarcontroller.text = 'f-1';
    expect(referencias(), isEmpty);

    controller.setEstadosSeleccionados(null);
    expect(referencias(), ['F-1']);
  });
}
