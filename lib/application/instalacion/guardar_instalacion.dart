import 'package:skala/application/instalacion/enviar_porcentaje_instalacion.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/instalacion.dart';
import 'package:skala/domian/repositories/instalacion_repository.dart';
import 'package:skala/domian/repositories/pending_sync_repository.dart';
import 'package:skala/domian/services/porcentaje_instalacion_reglas.dart';

class GuardarInstalacionUseCase {
  GuardarInstalacionUseCase(
    this._repository,
    this._enviarPorcentaje, {
    PendingSyncRepository? pending,
    AppLogger? logger,
  })  : _pending = pending,
        _logger = logger ?? AppLogger.instance;

  final InstalacionRepository _repository;
  final EnviarPorcentajeInstalacionUseCase _enviarPorcentaje;
  final PendingSyncRepository? _pending;
  final AppLogger _logger;

  // Fix: local + POST API (doc porcentaje-instalacion); referencia = código etiqueta.
  Future<void> call({
    required String obra,
    required double porcentaje,
    List<DateTime?> fechasPasos = const [],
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
      ),
    );

    final porcentajeApi =
        PorcentajeInstalacionReglas.porcentajeEntero(normalizado).toDouble();

    try {
      await _enviarPorcentaje(
        codigoEtiqueta: obraLimpia,
        porcentaje: normalizado,
      );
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
          id: 'porcentaje_$obraLimpia',
          type: PendingSyncEntry.typePorcentaje,
          payload: {
            'codigo': obraLimpia,
            'porcentaje': porcentajeApi,
          },
          createdAtIso: DateTime.now().toIso8601String(),
        ),
      );
    }
  }
}
