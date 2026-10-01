import 'package:skala/application/noconformidades/enviar_noconformidad.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';
import 'package:skala/domain/services/recibido_pieza_reglas.dart';

/// Fix: al recibir la remisión, las piezas cuyo RECIBIDO no coincide con lo
/// enviado se registran como no conformidad con la observación y las fotos.
/// Una NC por orden de producción (el POST acepta una sola) con sus piezas.
/// Fix: RECIBIDO es por pieza (/api/v1/piezas); la NC de cada OP lleva solo
/// las piezas que no llegaron.
class EnviarNoconformidadRecepcionUseCase {
  EnviarNoconformidadRecepcionUseCase(
    this._repository,
    this._enviarNoconformidad, {
    AppLogger? logger,
  }) : _logger = logger ?? AppLogger.instance;

  static const _tag = 'Noconformidad';
  final NoconformidadRepository _repository;
  final EnviarNoconformidadUseCase _enviarNoconformidad;
  final AppLogger _logger;

  // Fix: devuelve los mensajes de las NC rechazadas para mostrarlos en
  // pantalla (antes solo quedaban en el log y el usuario no se enteraba).
  Future<List<String>> call({
    required String codigoRemision,
    required List<PiezaObra> pieces,
    required Map<String, String> recibidoPorOp,
    required String observacion,
    required List<String> imagePaths,
  }) async {
    final piecesByOrder = _groupDiscrepancies(pieces, recibidoPorOp);
    if (piecesByOrder.isEmpty) return const [];

    final failures = <String>[];
    final existingKeys = await _existingKeys();
    for (final entry in piecesByOrder.entries) {
      final key = 'recepcion_${codigoRemision}_${entry.key}';
      // Fix: la misma OP puede estar en otra remisión; la clave incluye la
      // remisión y evita duplicar si la recepción se reintenta.
      if (existingKeys.contains(key)) continue;

      final item = _build(
        key: key,
        codigoRemision: codigoRemision,
        productionOrder: entry.key,
        pieces: entry.value,
        observacion: observacion.trim(),
        imagePaths: imagePaths,
      );
      try {
        await _enviarNoconformidad(item);
      } on AppException catch (e) {
        // Fix: la recepción ya se envió; un rechazo de la NC no la revierte.
        _logger.warning(
          'NC de recepción ${entry.key} no enviada: $e',
          tag: _tag,
        );
        failures.add('OP ${entry.key}: ${e.message}');
      }
    }
    return failures;
  }

  Map<String, List<int>> _groupDiscrepancies(
    List<PiezaObra> pieces,
    Map<String, String> recibidoPorOp,
  ) {
    final result = <String, Set<int>>{};
    for (final piece in pieces) {
      final productionOrder = piece.productionOrder.trim();
      if (productionOrder.isEmpty) continue;
      if (!RecibidoPiezaReglas.piezaConDiscrepancia(piece, recibidoPorOp)) {
        continue;
      }
      result.putIfAbsent(productionOrder, () => <int>{}).add(piece.piece);
    }
    return {
      for (final entry in result.entries)
        entry.key: entry.value.toList()..sort(),
    };
  }

  Future<Set<String>> _existingKeys() async {
    try {
      final items = await _repository.fetchAll();
      return items.map((item) => item.op).toSet();
    } on AppException catch (e) {
      _logger.warning('No se pudieron leer NC locales: $e', tag: _tag);
      return const {};
    }
  }

  Noconformidad _build({
    required String key,
    required String codigoRemision,
    required String productionOrder,
    required List<int> pieces,
    required String observacion,
    required List<String> imagePaths,
  }) {
    return Noconformidad(
      id: 'nc-$key',
      referencia: codigoRemision,
      descripcion: 'Recepción',
      detalle: 'No conformidad',
      estado: EstadoNoconformidad.noResuelto,
      op: key,
      observacion: observacion,
      imagenPaths: List<String>.from(imagePaths),
      codigoRemision: codigoRemision,
      productionOrder: productionOrder,
      piece: pieces.first,
      pieces: pieces,
    );
  }
}
