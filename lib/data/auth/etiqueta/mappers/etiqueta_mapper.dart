import 'package:skala/domian/entities/etiqueta.dart';

/// Fix: JSON de GET /api/v1/etiqueta/{codigo} → entidad de dominio.
class EtiquetaMapper {
  static Etiqueta fromData(Map<String, dynamic> json) {
    return Etiqueta(
      codigoProducto: _asString(json['codigo_producto']),
      pieza: _asInt(json['pieza'], fallback: 1),
      ordenProduccion: _asString(json['orden_produccion']),
      tipoEtiqueta: _asString(json['tipo_etiqueta']),
      cantidad: _asInt(json['cantidad'], fallback: 1),
      porcentajeInstalacion: _asDouble(json['porcentaje_instalacion']),
      consecutivoEtiqueta: _asInt(json['consecutivo_etiqueta'], fallback: 1),
      consecutivoEtiquetaTotal: _asInt(
        json['consecutivo_etiqueta_total'],
        fallback: 1,
      ),
      estado: _asInt(json['estado']),
      consecutivoRadicado: _asString(json['consecutivo_radicado']),
      nombreObra: _asString(json['nombre_obra']),
      consecutivoRemision: _asString(json['consecutivo_remision']),
      cantidadRecibida: _asIntOrNull(json['cantidad_recibida']),
      faltante: _asIntOrNull(json['faltante']),
      fechaRecepcion: _asDateTime(json['fecha_recepcion']),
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

  static int? _asIntOrNull(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }

  static DateTime? _asDateTime(Object? value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString().trim());
  }
}
