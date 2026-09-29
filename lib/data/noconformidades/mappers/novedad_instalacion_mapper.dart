import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';

// Fix: JSON de /novedades/instalacion y sus adjuntos → entidades.
abstract final class NovedadInstalacionMapper {
  static NovedadInstalacion fromJson(Map<String, dynamic> json) {
    return NovedadInstalacion(
      code: _asInt(json['codigo']),
      productionOrder: _asString(json['orden_produccion']),
      description: _asString(json['descripcion']),
      statusCode: _asInt(json['estado']),
      statusName: _asString(json['nombre_estado']),
      createdByName: _asString(json['nombre_usuario_crea']),
      attachmentsCount: _asInt(json['cantidad_adjuntos']),
      // Fix: viene con zona horaria (-05:00); se muestra en hora local.
      date: DateTime.tryParse(_asString(json['fecha']))?.toLocal(),
    );
  }

  // Fix: mismas claves del API para que la cache SQLite se lea con fromJson.
  static Map<String, Object?> toJson(NovedadInstalacion item) => {
    'codigo': item.code,
    'orden_produccion': item.productionOrder,
    'descripcion': item.description,
    'estado': item.statusCode,
    'nombre_estado': item.statusName,
    'nombre_usuario_crea': item.createdByName,
    'cantidad_adjuntos': item.attachmentsCount,
    'fecha': item.date?.toIso8601String(),
  };

  // Fix: se usa la url (no el base64 `contenido`) para no cargar el payload.
  static SeguimientoAdjunto attachmentFromJson(Map<String, dynamic> json) {
    return SeguimientoAdjunto(
      code: _asInt(json['codigo']),
      name: _asString(json['nombre']),
      url: _asString(json['url']),
    );
  }

  static String _asString(Object? value) =>
      value == null ? '' : value.toString().trim();

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(_asString(value)) ?? 0;
  }
}
