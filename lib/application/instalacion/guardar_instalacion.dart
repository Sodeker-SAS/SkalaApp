import 'package:skala/application/instalacion/avance_instalacion_payload.dart';
import 'package:skala/application/instalacion/enviar_avance_instalacion_pieza.dart';
import 'package:skala/application/instalacion/enviar_porcentaje_instalacion.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/instalacion.dart';
import 'package:skala/domain/repositories/instalacion_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';
import 'package:skala/domain/services/porcentaje_instalacion_reglas.dart';

class GuardarInstalacionUseCase {
  GuardarInstalacionUseCase(
    this._repository,
    this._enviarPorcentaje,
    this._enviarAvancePieza, {
    PendingSyncRepository? pending,
    AppLogger? logger,
  }) : _pending = pending,
       _logger = logger ?? AppLogger.instance;

  final InstalacionRepository _repository;
  final EnviarPorcentajeInstalacionUseCase _enviarPorcentaje;
  // Fix: con OP + pieza se usa el endpoint por pieza; sin pieza, el legacy.
  final EnviarAvanceInstalacionPiezaUseCase _enviarAvancePieza;
  final PendingSyncRepository? _pending;
  final AppLogger _logger;

  // Fix: local + POST API (doc porcentaje-instalacion); `obra` es la clave
  // local (OP-P{pieza} o la OP en legacy).
  Future<void> call({
    required String obra,
    required double porcentaje,
    List<DateTime?> fechasPasos = const [],
    String? productionOrder,
    int? piece,
    Set<int> completedSteps = const {},
  }) async {
    final obraLimpia = obra.trim();
    if (obraLimpia.isEmpty) {
      throw const ValidationException('La obra es obligatoria para guardar');
    }

    final normalizado = PorcentajeInstalacionReglas.normalizar(porcentaje);

    await _repository.guardarInstalacion(
      Instalacion(
        obra: obraLimpia,
        porcentaje: normalizado,
        fechasPasos: fechasPasos,
        // Fix: al guardar, los pasos registrados ya no se pueden revertir.
        pasosGuardados: {...completedSteps},
      ),
    );

    final porcentajeApi = PorcentajeInstalacionReglas.porcentajeEntero(
      normalizado,
    ).toDouble();
    final avance = productionOrder != null && piece != null
        ? _enviarAvancePieza.construir(
            productionOrder: productionOrder,
            piece: piece,
            porcentaje: normalizado,
            completedSteps: completedSteps,
          )
        : null;

    try {
      if (avance != null) {
        await _enviarAvancePieza(avance);
      } else {
        await _enviarPorcentaje(
          codigoEtiqueta: obraLimpia,
          porcentaje: normalizado,
        );
      }
      // Fix: marca cuándo el API confirmó el %; lo usa la purga de 7 días.
      // Fallo al marcar no es un fallo de envío: solo se loguea.
      try {
        await _repository.marcarSincronizado(obraLimpia);
      } on StorageException catch (e, st) {
        _logger.warning(
          'Porcentaje enviado; no se pudo marcar sincronizado: $e',
          tag: 'Instalacion',
        );
        _logger.error(
          'Marcar sincronizado',
          error: e,
          stackTrace: st,
          tag: 'Instalacion',
        );
      }
    } on AppException catch (e) {
      final pending = _pending;
      // Fix: local ya guardado; si falla red/auth, encola % para flush.
      if (pending == null) rethrow;
      if (e is! NetworkException && e is! AuthException) rethrow;
      _logger.warning(
        'Porcentaje no enviado; cola local: $e',
        tag: 'Instalacion',
      );
      await pending.enqueue(
        PendingSyncEntry(
          // Fix: id en minúsculas = clave local; la purga de 7 días lo compara.
          id: 'porcentaje_${obraLimpia.toLowerCase()}',
          type: PendingSyncEntry.typePorcentaje,
          payload: avance != null
              ? AvanceInstalacionPayload.toPayload(avance, localKey: obraLimpia)
              : {'codigo': obraLimpia, 'porcentaje': porcentajeApi},
          createdAtIso: DateTime.now().toIso8601String(),
        ),
      );
    }
  }
}
