import 'package:skala/application/noconformidades/enviar_noconformidad.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';
import 'package:skala/domain/services/recibido_remision_reglas.dart';

/// Fix: al recibir la remisión, las piezas cuyo RECIBIDO no coincide con lo
/// enviado se registran como no conformidad con la observación y las fotos.
/// Una NC por orden de producción (el POST acepta una sola) con sus piezas.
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

  Future<void> call({
    required String codigoRemision,
    required List<DetallesRemisionDetalles> detalles,
    required Map<String, String> recibidoPorOp,
    required String observacion,
    required List<String> imagePaths,
  }) async {
    final piecesByOrder = _groupDiscrepancies(detalles, recibidoPorOp);
    if (piecesByOrder.isEmpty) return;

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
      }
    }
  }

  Map<String, List<int>> _groupDiscrepancies(
    List<DetallesRemisionDetalles> detalles,
    Map<String, String> recibidoPorOp,
  ) {
    final result = <String, Set<int>>{};
    for (final detalle in detalles) {
      final productionOrder = detalle.op.trim();
      if (productionOrder.isEmpty) continue;
      if (!RecibidoRemisionReglas.piezaConDiscrepancia(
        detalle,
        recibidoPorOp,
      )) {
        continue;
      }
      result.putIfAbsent(productionOrder, () => <int>{}).add(detalle.pieza);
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
