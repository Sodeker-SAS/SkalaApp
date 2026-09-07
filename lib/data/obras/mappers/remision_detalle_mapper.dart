import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';

/// Resultado de GET /api/v1/remision/{consecutivo} (data.encabezado + data.detalles).
class RemisionDetalleMapped {
  const RemisionDetalleMapped({
    required this.general,
    required this.detalles,
  });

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
      // Fix: obra/dirección no vienen en encabezado; UI usa Obra de la ruta.
      conductor: _asString(json['conductor']),
      transportadora: _asString(json['transportadora']),
      placa: _asString(json['placa_vehiculo'] ?? json['placa']),
      selloSeguridad: _asString(json['sello_seguridad']),
      valor: _asDouble(json['valor']),
      observacion: _asString(json['observacion']),
    );
  }

  static List<DetallesRemisionDetalles> detallesFromJsonList(List<dynamic> data) {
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
    // Fix: puente API → entidad UI (orden_produccion→op, tipo_etiqueta→descripcion).
    final op = _asInt(json['orden_produccion'] ?? json['op']);
    final pieza = _asInt(json['pieza'], fallback: 1);
    final cantidad = _asInt(json['cantidad'], fallback: 1);

    return DetallesRemisionDetalles(
      op: op,
      descripcion: _asString(json['tipo_etiqueta'] ?? json['descripcion']),
      cantidad: cantidad,
      cantArticulos: pieza,
      articulos: _asString(json['codigo_producto'] ?? json['articulos']),
      noconformidad: null,
      estado: null,
    );
  }

  static String _asString(Object? value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  static double _asDouble(Object? value) {
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString().trim() ?? '') ?? 0;
  }

  static int _asInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString().trim() ?? '') ?? fallback;
  }
}
