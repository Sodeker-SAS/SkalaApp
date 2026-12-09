import 'package:flutter_test/flutter_test.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/logging/noop_logger.dart';
import 'package:skala/core/network/network_status.dart';
import 'package:skala/data/instalacion_referencia/datasources/instalacion_referencia_local_datasource.dart';
import 'package:skala/data/instalacion_referencia/datasources/instalacion_referencia_remote_datasource.dart';
import 'package:skala/data/instalacion_referencia/repositories/instalacion_referencia_repository_impl.dart';
import 'package:skala/domain/entities/instalacion_lote.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

import '../../application/instalacion_referencia/fakes.dart';

class _Remote implements InstalacionReferenciaRemoteDatasource {
  Object? failWith;
  List<dynamic> units = [];
  final List<List<Map<String, dynamic>>> posted = [];

  @override
  Future<List<dynamic>> fetchUnits({
    required String obraCode,
    required int? contractItemId,
  }) async {
    if (failWith != null) throw failWith!;
    return units;
  }

  @override
  Future<void> installBatch({
    required List<Map<String, dynamic>> pieces,
    required List<String> steps,
  }) async {
    if (failWith != null) throw failWith!;
    posted.add(pieces);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Local implements InstalacionReferenciaLocalDatasource {
  final Map<String, List<dynamic>> store = {};

  @override
  Future<List<dynamic>?> read(String key) async => store[key];

  @override
  Future<void> write(String key, List<dynamic> data) async => store[key] = data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Network implements NetworkStatus {
  bool online = true;

  @override
  Future<bool> get isOnline async => online;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Pending implements PendingSyncRepository {
  final List<PendingSyncEntry> entries = [];

  @override
  Future<void> enqueue(PendingSyncEntry entry) async => entries.add(entry);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() => registerAppLogger(NoopLogger()));

  late _Remote remote;
  late _Local local;
  late _Network network;
  late _Pending pending;
  late InstalacionReferenciaRepositoryImpl repo;

  final unitJson = {
    'orden_produccion': 'OP-1',
    'pieza': 1,
    'id_item_contrato': 10,
    'estado_recibe_obra': 1,
    'porcentaje_instalacion': 0,
    'estado_instalacion': 0,
    'proceso_instalacion': <String>[],
  };

  setUp(() {
    remote = _Remote()..units = [unitJson];
    local = _Local();
    network = _Network();
    pending = _Pending();
    repo = InstalacionReferenciaRepositoryImpl(
      remote,
      local,
      network: network,
      pending: pending,
    );
  });

  test('con red guarda la caché y sin red la usa', () async {
    expect(
      (await repo.fetchUnits(obraCode: 'OB-1', contractItemId: 10)).length,
      1,
    );

    network.online = false;
    remote.failWith = StateError('no debería llamarse');

    final offline = await repo.fetchUnits(obraCode: 'OB-1', contractItemId: 10);
    expect(offline.single.installationKey, 'OP-1-P1');
  });

  test('si falla la red cae a la caché; sin caché avisa', () async {
    remote.failWith = const NetworkException('caída');

    await expectLater(
      () => repo.fetchUnits(obraCode: 'OB-1', contractItemId: 10),
      throwsA(isA<NetworkException>()),
    );

    local.store[InstalacionReferenciaLocalDatasource.unitsKey('OB-1', 10)] = [
      unitJson,
    ];
    expect(
      (await repo.fetchUnits(obraCode: 'OB-1', contractItemId: 10)).length,
      1,
    );
  });

  test('sin red encola el lote y actualiza la caché', () async {
    await repo.fetchUnits(obraCode: 'OB-1', contractItemId: 10);
    network.online = false;

    final r = await repo.installBatch(
      InstalacionLote(
        obraCode: 'OB-1',
        units: [unidad(op: 'OP-1', pieza: 1)],
        steps: ['anclaje'],
      ),
    );

    expect(r, ResultadoInstalacionLote.encolado);
    expect(pending.entries.single.type, PendingSyncEntry.typeInstalacionLote);
    expect(pending.entries.single.payload['pasos'], ['anclaje']);

    final cached = await repo.fetchUnits(obraCode: 'OB-1', contractItemId: 10);
    expect(cached.single.installationSteps, ['anclaje']);
    expect(cached.single.isInProgress, isTrue);
  });

  test('un rechazo del servidor (422) no se encola', () async {
    remote.failWith = const ValidationException(
      'La pieza 1 no está recibida en obra.',
    );

    await expectLater(
      () => repo.installBatch(
        InstalacionLote(
          obraCode: 'OB-1',
          units: [unidad()],
          steps: ['anclaje'],
        ),
      ),
      throwsA(isA<ValidationException>()),
    );
    expect(pending.entries, isEmpty);
  });

  test('un error de red al enviar se encola', () async {
    remote.failWith = const NetworkException('timeout');

    final r = await repo.installBatch(
      InstalacionLote(obraCode: 'OB-1', units: [unidad()], steps: ['anclaje']),
    );

    expect(r, ResultadoInstalacionLote.encolado);
    expect(pending.entries.length, 1);
  });
}
