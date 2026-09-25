import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';

// Fix: JSON del backend ↔ entidades; lo usan el datasource remoto y la cache.
class SeguimientoObraMapper {
  SeguimientoObraMapper._();

  static SeguimientoObra fromJson(Map<String, dynamic> json) {
    return SeguimientoObra(
      code: _toInt(json['codigo']),
      description: (json['descripcion'] as String?)?.trim() ?? '',
      createdAt: DateTime.tryParse((json['fecha_crea'] as String?) ?? ''),
      createdByName: (json['nombre_usuario_crea'] as String?)?.trim() ?? '',
      typeName: (json['nombre_tipo_seguimiento'] as String?)?.trim() ?? '',
      attachmentCount: _toInt(json['cantidad_adjuntos']),
      remisionCode: _toNullableString(json['codigo_remision']),
    );
  }

  // Fix: mismas claves del API para que la cache se lea con fromJson.
  static Map<String, dynamic> toJson(SeguimientoObra item) => {
    'codigo': item.code,
    'descripcion': item.description,
    'fecha_crea': item.createdAt?.toIso8601String(),
    'nombre_usuario_crea': item.createdByName,
    'nombre_tipo_seguimiento': item.typeName,
    'cantidad_adjuntos': item.attachmentCount,
    'codigo_remision': item.remisionCode,
  };

  static SeguimientoAdjunto attachmentFromJson(Map<String, dynamic> json) {
    return SeguimientoAdjunto(
      code: _toInt(json['codigo']),
      name: (json['nombre'] as String?)?.trim() ?? '',
      url: (json['url'] as String?)?.trim() ?? '',
    );
  }

  static int _toInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('${value ?? ''}') ?? 0;
  }

  static String? _toNullableString(Object? value) {
    if (value == null) return null;
    final text = '$value'.trim();
    return text.isEmpty ? null : text;
  }
}
