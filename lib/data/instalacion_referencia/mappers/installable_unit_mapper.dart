import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/data/instalacion_referencia/mappers/json_lectura.dart';
import 'package:skala/domain/entities/installable_unit.dart';

/// JSON de GET /api/v1/piezas ↔ unidad instalable. `ubicacion_obra` es dónde
/// va en la obra; `ubicacion` del API (planta/remisión) no se usa aquí.
abstract final class InstallableUnitMapper {
  static List<InstallableUnit> fromJsonList(List<dynamic> data) => data
      .whereType<Map>()
      .map((e) => fromJson(Map<String, dynamic>.from(e)))
      .toList(growable: false);

  static InstallableUnit fromJson(Map<String, dynamic> json) {
    final siteLocation = JsonLectura.text(json['ubicacion_obra']);
    return InstallableUnit(
      productionOrder: JsonLectura.text(json['orden_produccion']) ?? '',
      piece: JsonLectura.integer(json['pieza']),
      totalPieces: JsonLectura.integer(json['total_piezas']),
      description: normalizeDisplayText(
        JsonLectura.text(json['descripcion']) ?? '',
      ),
      contractItemId: JsonLectura.nullableInt(json['id_item_contrato']),
      reference: JsonLectura.text(json['referencia']),
      siteLocation: siteLocation == null
          ? null
          : normalizeDisplayText(siteLocation),
      height: JsonLectura.nullableDouble(json['alto']),
      width: JsonLectura.nullableDouble(json['largo']),
      isReceivedAtSite: JsonLectura.integer(json['estado_recibe_obra']) == 1,
      installationPercentage:
          JsonLectura.nullableDouble(json['porcentaje_instalacion']) ?? 0,
      installationStatus: JsonLectura.integer(json['estado_instalacion']),
      installedAt: JsonLectura.date(json['fecha_instalacion']),
      installationSteps: JsonLectura.strings(json['proceso_instalacion']),
      remissions: JsonLectura.strings(json['remisiones']),
    );
  }

  static Map<String, dynamic> toJson(InstallableUnit u) => {
    'orden_produccion': u.productionOrder,
    'pieza': u.piece,
    'total_piezas': u.totalPieces,
    'descripcion': u.description,
    'id_item_contrato': u.contractItemId,
    'referencia': u.reference,
    'ubicacion_obra': u.siteLocation,
    'alto': u.height,
    'largo': u.width,
    'estado_recibe_obra': u.isReceivedAtSite ? 1 : 0,
    'porcentaje_instalacion': u.installationPercentage,
    'estado_instalacion': u.installationStatus,
    'fecha_instalacion': u.installedAt?.toIso8601String(),
    'proceso_instalacion': u.installationSteps,
    'remisiones': u.remissions,
  };
}
