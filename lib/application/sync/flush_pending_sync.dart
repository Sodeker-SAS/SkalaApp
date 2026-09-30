import 'package:skala/application/push/notify_driver_signed.dart';
import 'package:skala/application/seguimiento/seguimiento_pending_attachments.dart';
import 'package:skala/application/sync/recibe_obra_pending_payload.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/entities/etiqueta_recepcion.dart';
import 'package:skala/domain/entities/firma_digital.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/entities/seguimiento/publicacion_seguimiento.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/domain/repositories/etiqueta_repository.dart';
import 'package:skala/domain/repositories/firma_repository.dart';
import 'package:skala/domain/repositories/instalacion_repository.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';
import 'package:skala/domain/repositories/pending_sync_repository.dart';
import 'package:skala/domain/repositories/recepcion_remision_repository.dart';
import 'package:skala/domain/repositories/recibe_obra_repository.dart';
import 'package:skala/domain/repositories/seguimiento_repository.dart';

/// Fix: al recuperar red, envía recepción/%/firma pendientes guardados en local.
class FlushPendingSync {
  FlushPendingSync({
    required PendingSyncRepository pending,
    required RecepcionRemisionRepository recepcion,
    required RecibeObraRepository recibeObra,
    required EtiquetaRepository etiqueta,
    required FirmaRepository firma,
    required InstalacionRepository instalacion,
    required SeguimientoRepository seguimiento,
    required NoconformidadRepository noconformidad,
    NotifyDriverSignedUseCase? notifyDriverSigned,
    AppLogger? logger,
  }) : _pending = pending,
       _recepcion = recepcion,
       _recibeObra = recibeObra,
       _etiqueta = etiqueta,
       _firma = firma,
       _instalacion = instalacion,
       _seguimiento = seguimiento,
       _noconformidad = noconformidad,
       _notifyDriverSigned = notifyDriverSigned,
       _logger = logger ?? AppLogger.instance;

  final PendingSyncRepository _pending;
  final RecepcionRemisionRepository _recepcion;
  final RecibeObraRepository _recibeObra;
  final EtiquetaRepository _etiqueta;
  final FirmaRepository _firma;
  final InstalacionRepository _instalacion;
  final SeguimientoRepository _seguimiento;
  final AppLogger _logger;
  final NoconformidadRepository _noconformidad;
  final NotifyDriverSignedUseCase? _notifyDriverSigned;

  static Future<int>? _inFlight;

  Future<int> call() {
    final running = _inFlight;
    if (running != null) return running;
    final run = _flushAll().whenComplete(() => _inFlight = null);
    _inFlight = run;
    return run;
  }

  Future<int> _flushAll() async {
    final items = await _pending.listPending();
    if (items.isEmpty) return 0;

    var flushed = 0;
    for (final item in items) {
      try {
        await _flushOne(item);
        await _pending.remove(item.id);
        flushed++;
      } catch (e, st) {
        _logger.warning(
          'Pendiente ${item.type}/${item.id} no enviado: $e',
          tag: 'PendingSync',
        );
        _logger.error(
          'Flush item',
          error: e,
          stackTrace: st,
          tag: 'PendingSync',
        );
        // Fix: dejar el resto en cola; no borrar si falló el envío.
      }
    }
    _logger.info(
      'Flush pendientes: $flushed/${items.length}',
      tag: 'PendingSync',
    );
    return flushed;
  }

  Future<void> _flushOne(PendingSyncEntry item) async {
    switch (item.type) {
      case PendingSyncEntry.typeRecepcion:
        await _flushRecepcion(item.payload);
      case PendingSyncEntry.typeRecibeObra:
        await _flushRecibeObra(item.payload);
      case PendingSyncEntry.typePorcentaje:
        await _flushPorcentaje(item.payload);
      case PendingSyncEntry.typeFirma:
        await _flushFirma(item.payload);
      case PendingSyncEntry.typeSeguimiento:
        await _flushSeguimiento(item.payload);
      case PendingSyncEntry.typeNoconformidad:
        await _flushNoconformidad(item.payload);
      default:
        // Fix: antes se borraba la entrada; un tipo desconocido (p. ej. de otra
        // versión de la app) es trabajo del usuario, se conserva en la cola.
        throw SyncException('Tipo pending desconocido: ${item.type}');
    }
  }

  Future<void> _flushRecepcion(Map<String, dynamic> payload) async {
    final codigo = (payload['codigoRemision'] as String? ?? '').trim();
    final raw = payload['etiquetas'];
    // Fix: los payloads inválidos hacían `return` y `call()` los daba por
    // enviados y los borraba de la cola (pérdida silenciosa). Ahora lanzan
    // y quedan en cola, con warning en el log.
    if (codigo.isEmpty || raw is! List) {
      throw const ValidationException('Payload de recepción inválido');
    }
    final etiquetas = raw
        .whereType<Map>()
        .map(
          (e) => EtiquetaRecepcion(
            codigoProducto: (e['codigo_producto'] as String? ?? '').trim(),
            cantidadRecibida: (e['cantidad_recibida'] as num?)?.toInt() ?? 0,
          ),
        )
        .where((e) => e.codigoProducto.isNotEmpty)
        .toList();
    if (etiquetas.isEmpty) {
      throw const ValidationException('Recepción sin etiquetas válidas');
    }
    // Fix: reenviar observación encolada junto a las cantidades RECIBIDO.
    final observacion = (payload['observacion'] as String? ?? '').trim();
    await _recepcion.enviarRecepcion(
      codigoRemision: codigo,
      etiquetas: etiquetas,
      observacion: observacion,
    );
  }

  Future<void> _flushRecibeObra(Map<String, dynamic> payload) async {
    final codigo = (payload['codigoRemision'] as String? ?? '').trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Payload de recepción sin remisión');
    }
    await _recibeObra.enviarRecepcion(
      codigoRemision: codigo,
      piezas: parseRecibeObraPiezas(payload),
      observacion: (payload['observacion'] as String? ?? '').trim(),
    );
  }

  Future<void> _flushPorcentaje(Map<String, dynamic> payload) async {
    final codigo = (payload['codigo'] as String? ?? '').trim();
    final porcentaje = (payload['porcentaje'] as num?)?.toDouble();
    if (codigo.isEmpty || porcentaje == null) {
      throw const ValidationException('Payload de porcentaje inválido');
    }
    await _etiqueta.actualizarPorcentajeInstalacion(
      codigo: codigo,
      porcentaje: porcentaje,
    );
    // Fix: marca sincronizado (soporte purga 7 días). Si falla, solo se loguea
    // aquí (no se deja propagar) para no reencolar y reenviar duplicado.
    try {
      await _instalacion.marcarSincronizado(codigo);
    } on StorageException catch (e, st) {
      _logger.warning(
        'Porcentaje flusheado; no se pudo marcar sincronizado: $e',
        tag: 'PendingSync',
      );
      _logger.error(
        'Marcar sincronizado tras flush',
        error: e,
        stackTrace: st,
        tag: 'PendingSync',
      );
    }
  }

  Future<void> _flushFirma(Map<String, dynamic> payload) async {
    final codigo = (payload['codigoRemision'] as String? ?? '').trim();
    final firmaB64 = payload['firmaB64'] as String?;
    if (codigo.isEmpty || firmaB64 == null || firmaB64.isEmpty) {
      throw const ValidationException('Payload de firma inválido');
    }

    final tipo = _tipoFromName(payload['tipo'] as String?);
    if (tipo == null) {
      throw const ValidationException('Tipo de firma desconocido');
    }

    final fechaIso = payload['fechaIso'] as String?;
    final fecha =
        (fechaIso != null ? DateTime.tryParse(fechaIso) : null) ??
        DateTime.now();
    // Fix: reenviar observación encolada junto a su firma.
    final observacion = (payload['observacion'] as String? ?? '').trim();

    await _firma.enviarFirmaRemision(
      codigoRemision: codigo,
      firma: FirmaDigital(firmaB64: firmaB64, fecha: fecha),
      tipo: tipo,
      observacion: observacion,
    );
    if (tipo == TipoFirmaRemision.transportadoPor) {
      await _notifyDriverSigned?.call(codigoRemision: codigo);
    }
  }

  Future<void> _flushSeguimiento(Map<String, dynamic> payload) async {
    final id = (payload['id'] as String? ?? '').trim();
    if (id.isEmpty) {
      throw const ValidationException('Payload de seguimiento inválido');
    }

    final fechaIso = payload['fechaIso'] as String?;
    final fecha =
        (fechaIso != null ? DateTime.tryParse(fechaIso) : null) ??
        DateTime.now();

    final publicacion = PublicacionSeguimiento(
      id: id,
      texto: (payload['texto'] as String?) ?? '',
      codigosRemision:
          (payload['codigosRemision'] as List?)?.whereType<String>().toList() ??
          const [],
      fecha: fecha,
      projectCode: (payload['projectCode'] as String? ?? '').trim(),
      remisionCode: payload['remisionCode'] as String?,
    );
    final attachments = parseSeguimientoPendingAttachments(id, payload);

    await _seguimiento.enviarPublicacion(publicacion, attachments);
  }

  TipoFirmaRemision? _tipoFromName(String? name) {
    for (final tipo in TipoFirmaRemision.values) {
      if (tipo.name == name) return tipo;
    }
    return null;
  }

  // Fix: formato de EnviarNoconformidadUseCase (POST /novedades/instalacion).
  Future<void> _flushNoconformidad(Map<String, dynamic> payload) async {
    final op = (payload['op'] as String? ?? '').trim();
    if (op.isEmpty) {
      throw const ValidationException('Payload de no conformidad inválido');
    }
    final item = Noconformidad(
      id: 'nc-$op',
      referencia: '',
      descripcion: '',
      detalle: '',
      estado: EstadoNoconformidad.noResuelto,
      op: op,
      observacion: (payload['descripcion'] as String?) ?? '',
      productionOrder: (payload['productionOrder'] as String?) ?? '',
      piece: (payload['piece'] as num?)?.toInt() ?? 1,
      // Fix: NC desde recepción encolada con su lista de piezas.
      pieces: [
        for (final raw in (payload['pieces'] as List?) ?? const [])
          if (raw is num) raw.toInt(),
      ],
      registeredAt: DateTime.tryParse(payload['fechaIso'] as String? ?? ''),
    );
    final attachments = [
      for (final raw in (payload['attachments'] as List?) ?? const [])
        if (raw is Map)
          SeguimientoAttachment(
            fileName: raw['fileName']?.toString() ?? '',
            base64Content: raw['base64Content']?.toString() ?? '',
          ),
    ];
    await _noconformidad.enviar(item, attachments);
  }
}
