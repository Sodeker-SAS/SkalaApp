import 'package:flutter_test/flutter_test.dart';
import 'package:skala/application/sync/instalacion_lote_pending_flush.dart';
import 'package:skala/data/instalacion_referencia/mappers/architectural_reference_mapper.dart';
import 'package:skala/data/instalacion_referencia/mappers/installable_unit_mapper.dart';

void main() {
  test('referencia del API, incluida «Sin referencia»', () {
    final refs = ArchitecturalReferenceMapper.fromJsonList([
      {
        'id_item_contrato': 44974,
        'referencia': 'P-04',
        'serie': 'TUBO+U',
        'ubicacion': 'terraza',
        'ordenes': 2,
        'total': '5',
        'recibidas': 4,
        'pendientes_instalar': 1,
        'en_proceso': 1,
        'instaladas': 2,
      },
      {'id_item_contrato': null, 'referencia': null, 'total': 7},
    ]);

    expect(refs.first.contractItemId, 44974);
    expect(refs.first.location, 'TERRAZA');
    expect(refs.first.total, 5);
    expect(refs.first.toInstall, 2);
    expect(refs.last.isUnreferenced, isTrue);
    expect(
      ArchitecturalReferenceMapper.fromJson(
        ArchitecturalReferenceMapper.toJson(refs.first),
      ).reference,
      'P-04',
    );
  });

  test('unidad del API ida y vuelta por la caché', () {
    final unit = InstallableUnitMapper.fromJson({
      'orden_produccion': '600020100003',
      'pieza': 2,
      'total_piezas': 4,
      'descripcion': 'ventana',
      'id_item_contrato': 10,
      'referencia': 'V-1',
      'ubicacion': 'remision',
      'ubicacion_obra': 'apto 101',
      'alto': 1200,
      'largo': '850.5',
      'estado_recibe_obra': 1,
      'porcentaje_instalacion': 40,
      'estado_instalacion': 1,
      'proceso_instalacion': ['anclaje', 'aluminio'],
      'remisiones': ['1140'],
    });

    expect(unit.siteLocation, 'APTO 101');
    expect(unit.width, 850.5);
    expect(unit.installationKey, '600020100003-P2');
    expect(unit.isInProgress, isTrue);

    final again = InstallableUnitMapper.fromJson(
      InstallableUnitMapper.toJson(unit),
    );
    expect(again.installationSteps, ['anclaje', 'aluminio']);
    expect(again.isReceivedAtSite, isTrue);
    expect(again.height, 1200);
  });

  test('payload de la cola: descarta piezas mal formadas', () {
    final pieces = InstalacionLotePendingFlush.parsePieces({
      'piezas': [
        {'orden_produccion': ' OP-1 ', 'pieza': 1},
        {'orden_produccion': '', 'pieza': 2},
        {'orden_produccion': 'OP-2'},
      ],
    });

    expect(pieces.length, 1);
    expect(pieces.single.productionOrder, 'OP-1');
  });
}
