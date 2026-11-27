import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/especificacion_remision.dart';

class EspecificacionRemisionMapper {
  const EspecificacionRemisionMapper._();

  static List<EspecificacionRemision> fromJsonList(List<dynamic> data) => data
      .whereType<Map<String, dynamic>>()
      .map(fromJson)
      .toList(growable: false);

  static EspecificacionRemision fromJson(Map<String, dynamic> json) {
    return EspecificacionRemision(
      reference: _string(json['referencia']),
      glass: normalizeDisplayText(_string(json['vidrio'])),
      length: _string(json['largo'] ?? ['alto']),
      width: _string(json['ancho']),
      aluminumColor: normalizeDisplayText(
        _string(json['color_aluminio'] ?? json['color']),
      ),
      quantity: _int(json['cantidad']),
      installationPercentage: _double(json['porcentaje_instalacion']),
    );
  }

  static String _string(Object? value) => value?.toString().trim() ?? '';

  static int _int(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString().trim() ?? '') ?? 0;
  }

  static double _double(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString().trim() ?? '') ?? 0;
  }
}
