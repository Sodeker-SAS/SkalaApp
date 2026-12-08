import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/data/instalacion_referencia/mappers/json_lectura.dart';
import 'package:skala/domain/entities/architectural_reference.dart';

/// JSON de GET /api/v1/obras/{codigo_obra}/referencias ↔ entidad. toJson usa
/// las mismas claves del API para guardar la caché.
abstract final class ArchitecturalReferenceMapper {
  static List<ArchitecturalReference> fromJsonList(List<dynamic> data) => data
      .whereType<Map>()
      .map((e) => fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  static ArchitecturalReference fromJson(Map<String, dynamic> json) {
    final location = JsonLectura.text(json['ubicacion']);
    return ArchitecturalReference(
      contractItemId: JsonLectura.nullableInt(json['id_item_contrato']),
      reference: JsonLectura.text(json['referencia']),
      series: JsonLectura.text(json['serie']),
      location: location == null ? null : normalizeDisplayText(location),
      orders: JsonLectura.integer(json['ordenes']),
      total: JsonLectura.integer(json['total']),
      received: JsonLectura.integer(json['recibidas']),
      pendingInstall: JsonLectura.integer(json['pendientes_instalar']),
      inProgress: JsonLectura.integer(json['en_proceso']),
      installed: JsonLectura.integer(json['instaladas']),
    );
  }

  static Map<String, dynamic> toJson(ArchitecturalReference r) => {
    'id_item_contrato': r.contractItemId,
    'referencia': r.reference,
    'serie': r.series,
    'ubicacion': r.location,
    'ordenes': r.orders,
    'total': r.total,
    'recibidas': r.received,
    'pendientes_instalar': r.pendingInstall,
    'en_proceso': r.inProgress,
    'instaladas': r.installed,
  };
}
