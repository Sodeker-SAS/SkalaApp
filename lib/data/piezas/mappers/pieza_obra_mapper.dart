import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/pieza_obra.dart';

/// Fix: JSON de GET /api/v1/piezas → entidad de dominio; tolera null y
/// números que lleguen como texto.
class PiezaObraMapper {
  const PiezaObraMapper._();

  static List<PiezaObra> fromJsonList(List<dynamic> data) => data
      .whereType<Map<String, dynamic>>()
      .map(fromJson)
      .toList(growable: false);

  static PiezaObra fromJson(Map<String, dynamic> json) {
    return PiezaObra(
      productionOrder: _string(json['orden_produccion']),
      piece: _int(json['pieza']),
      totalPieces: _int(json['total_piezas']),
      description: normalizeDisplayText(_string(json['descripcion'])),
      totalLabels: _int(json['total_etiquetas']),
      location: _string(json['ubicacion']),
      remissions: _stringList(json['remisiones']),
      obraCode: _string(json['codigo_obra']),
      obraName: normalizeDisplayText(_string(json['nombre_obra'])),
      isReceivedAtSite: _int(json['estado_recibe_obra']) == 1,
      receivedAtSiteDate: _date(json['fecha_recibe_obra']),
      installationPercentage: _double(json['porcentaje_instalacion']),
      installationStatus: _int(json['estado_instalacion']),
      installedAt: _date(json['fecha_instalacion']),
      installationSteps: _stringList(json['proceso_instalacion']),
      contractItemId: json['id_item_contrato'] == null
          ? null
          : _int(json['id_item_contrato']),
      reference: _string(json['referencia']).isEmpty
          ? null
          : _string(json['referencia']),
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

  static DateTime? _date(Object? value) {
    final text = value?.toString().trim() ?? '';
    return text.isEmpty ? null : DateTime.tryParse(text);
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) return const [];
    return value
        .map((e) => e?.toString().trim() ?? '')
        .where((e) => e.isNotEmpty)
        .toList(growable: false);
  }
}
