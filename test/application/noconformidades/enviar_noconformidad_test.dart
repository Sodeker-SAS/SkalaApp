import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:skala/application/noconformidades/enviar_noconformidad.dart';
import 'package:skala/application/noconformidades/noconformidades_change_signal.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/logging/noop_logger.dart';
import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';

class _FakeRepository implements NoconformidadRepository {
  _FakeRepository({this.sendError});

  final AppException? sendError;
  final Set<String> saved = {};
  final Set<String> synced = {};

  @override
  Future<void> guardar(Noconformidad item) async => saved.add(item.op);

  @override
  Future<void> enviar(
    Noconformidad item,
    List<SeguimientoAttachment> attachments,
  ) async {
    final error = sendError;
    if (error != null) throw error;
    synced.add(item.op);
  }

  @override
  Future<void> eliminar(String op) async => saved.remove(op);

  @override
  Future<List<Noconformidad>> fetchAll() async => const [];

  @override
  Future<Noconformidad?> obtenerPorOp(String op) async => null;

  @override
  Future<void> marcarSincronizado(String op) async => synced.add(op);

  @override
  Future<Uint8List> leerImagenLocal(String ruta) async => Uint8List(0);
}

class _FakePending implements PendingSyncRepository {
  final List<PendingSyncEntry> entries = [];

  @override
  Future<void> enqueue(PendingSyncEntry entry) async => entries.add(entry);

  @override
  Future<List<PendingSyncEntry>> listPending() async => entries;

  @override
  Future<void> remove(PendingSyncEntry entry) async {}

  @override
  Future<int> count() async => entries.length;
}

Noconformidad _item() => const Noconformidad(
  id: 'nc-recepcion_2_OP1',
  referencia: '2',
  descripcion: 'Recepción',
  detalle: 'No conformidad',
  estado: EstadoNoconformidad.noResuelto,
  op: 'recepcion_2_OP1',
  observacion: 'Falta la pieza 2',
  productionOrder: 'OP1',
  piece: 2,
  pieces: [2],
);

void main() {
  late NoconformidadesChangeSignal signal;
  late int notifications;

  setUpAll(() => registerAppLogger(NoopLogger()));

  setUp(() {
    signal = NoconformidadesChangeSignal();
    notifications = 0;
    signal.changes.listen((_) => notifications++);
  });

  test('NC enviada: avisa a las listas al terminar', () async {
    final repository = _FakeRepository();
    final useCase = EnviarNoconformidadUseCase(repository, changes: signal);

    await useCase(_item());
    await Future<void>.delayed(Duration.zero);

    expect(repository.synced, contains('recepcion_2_OP1'));
    expect(notifications, 1);
  });

  test('NC sin red: queda en cola y también avisa', () async {
    final pending = _FakePending();
    final useCase = EnviarNoconformidadUseCase(
      _FakeRepository(sendError: const NetworkException('sin red')),
      pending: pending,
      changes: signal,
    );

    await useCase(_item());
    await Future<void>.delayed(Duration.zero);

    expect(pending.entries.single.type, PendingSyncEntry.typeNoconformidad);
    expect(notifications, 1);
  });

  test('NC rechazada (422): se relanza y también avisa', () async {
    final repository = _FakeRepository(
      sendError: const ValidationException('inválida'),
    );
    final useCase = EnviarNoconformidadUseCase(repository, changes: signal);

    await expectLater(useCase(_item()), throwsA(isA<ValidationException>()));
    await Future<void>.delayed(Duration.zero);

    expect(repository.saved, isEmpty);
    expect(notifications, 1);
  });
}
