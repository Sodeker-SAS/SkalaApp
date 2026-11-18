import 'package:intl/intl.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domain/entities/firma_digital.dart';

/// Resultado de GET /api/v1/remision/{consecutivo} (data.encabezado + data.detalles).
class RemisionDetalleMapped {
  const RemisionDetalleMapped({required this.general, required this.detalles});

  final DetalleRemisionGeneral general;
  final List<DetallesRemisionDetalles> detalles;
}

/// Fix: mapper JSON detalle remisión → entidades UI (GENERAL + DETALLES).
class RemisionDetalleMapper {
  static RemisionDetalleMapped fromData(Map<String, dynamic> data) {
    final encabezadoRaw = data['encabezado'];
    if (encabezadoRaw is! Map) {
      throw const FormatException('Respuesta sin encabezado');
    }
    final encabezado = Map<String, dynamic>.from(encabezadoRaw);

    final detallesRaw = data['detalles'];
    final detallesList = detallesRaw is List ? detallesRaw : const <dynamic>[];

    return RemisionDetalleMapped(
      general: encabezadoFromJson(encabezado),
      detalles: detallesFromJsonList(detallesList),
    );
  }

  static DetalleRemisionGeneral encabezadoFromJson(Map<String, dynamic> json) {
    return DetalleRemisionGeneral(
      // Fix: el encabezado trae dirección/ciudad (sin nombre de obra); la UI
      // las usa cuando la ruta llega sin datos de obra (ej. desde notificación).
      ciudad: _asString(json['ciudad_obra']),
      direccion: _asString(json['direccion_obra']),
      conductor: _asString(json['conductor']),
      transportadora: _asString(json['transportadora']),
      placa: _asString(json['placa_vehiculo'] ?? json['placa']),
      selloSeguridad: _asString(json['sello_seguridad']),
      valor: _asDouble(json['valor']),
      observacion: _asString(json['observacion']),
      observacionRecibeObra: _asString(json['observacion_recibe_obra']),
      firmaTransportado: _firmaFromJson(
        json['firma_transportador'],
        json['fecha_firma_transportador'],
      ),
      firmaRecibida: _firmaFromJson(
        json['firma_recibe_obra'],
        json['fecha_firma_recibe_obra'],
      ),
    );
  }

  static List<DetallesRemisionDetalles> detallesFromJsonList(
    List<dynamic> data,
  ) {
    final result = <DetallesRemisionDetalles>[];

    for (final item in data) {
      try {
        if (item is! Map) continue;
        result.add(detalleFromJson(Map<String, dynamic>.from(item)));
      } catch (e, stackTrace) {
        // Fix: una línea inválida no tumba todo el detalle.
        AppLogger.instance.warning(
          'Línea de remisión omitida por mapeo inválido',
          tag: 'RemisionDetalle',
        );
        AppLogger.instance.error(
          'Error mapeando línea de remisión',
          error: e,
          stackTrace: stackTrace,
          tag: 'RemisionDetalle',
        );
      }
    }
    return result;
  }

  static DetallesRemisionDetalles detalleFromJson(Map<String, dynamic> json) {
    // Fix: Instalar/listado muestran codigo_producto (no orden_produccion).
    final codigoProducto = _asString(
      json['orden_produccion'] ?? json['op'] ?? json['orden_produccion'],
    );
    final pieza = _asInt(json['pieza'], fallback: 1);
    final cantidad = _asInt(json['cantidad'], fallback: 1);
    // Fix: API expone porcentaje_instalacion 0-100 por pieza; UI (anillo/reglas
    // de PorcentajeInstalacionReglas) espera fracción 0-1.
    final porcentajeInstalacion =
        _asDouble(json['porcentaje_instalacion']) / 100;

    return DetallesRemisionDetalles(
      op: codigoProducto,
      pieza: pieza,
      descripcion: _asString(json['tipo_etiqueta'] ?? json['descripcion']),
      cantidad: cantidad,
      cantArticulos: cantidad,
      articulos: codigoProducto,
      noconformidad: null,
      estado: null,
      porcentajeInstalacion: porcentajeInstalacion,
      // Fix: panel Instalar (alto/ancho/vidrio/acabado) desde campos API.
      alto: _asOptionalDouble(json['alto'] ?? json['altura']),
      ancho: _asOptionalDouble(json['ancho'] ?? json['anchura']),
      vidrio: _asOptionalString(json['vidrio'] ?? json['tipo_vidrio']),
      color: _asOptionalString(
        json['acabado'] ?? json['color'] ?? json['color_acabado'],
      ),
      // Fix: sembrar RECIBIDO en UI desde GET (antes se ignoraba cantidad_recibida).
      cantidadRecibida: _asOptionalInt(json['cantidad_recibida']),
      // Fix: código real de la etiqueta para el POST /recepcion.
      codigoProducto: _asString(json['codigo_producto']),
    );
  }

  static String _asString(Object? value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  static String? _asOptionalString(Object? value) {
    final text = _asString(value);
    return text.isEmpty ? null : text;
  }

  static double _asDouble(Object? value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString().trim() ?? '') ?? 0;
  }

  static double? _asOptionalDouble(Object? value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return double.tryParse(text);
  }

  static int _asInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString().trim() ?? '') ?? fallback;
  }

  // Fix: cantidad_recibida puede venir null si aún no hubo POST /recepcion.
  static int? _asOptionalInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return int.tryParse(text);
  }

  static final _fechaFirmaFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
  static FirmaDigital? _firmaFromJson(Object? b64Raw, Object? fechaRaw) {
    final b64 = _asString(b64Raw);
    if (b64.isEmpty) return null;
    final fechaText = _asString(fechaRaw);
    DateTime fecha;
    try {
      fecha = fechaText.isEmpty
          ? DateTime.now()
          : _fechaFirmaFormat.parse(fechaText);
    } catch (_) {
      fecha = DateTime.tryParse(fechaText) ?? DateTime.now();
    }
    return FirmaDigital(firmaB64: b64, fecha: fecha);
  }
}
