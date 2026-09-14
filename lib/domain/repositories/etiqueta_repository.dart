import 'package:skala/domain/entities/etiqueta.dart';

/// Fix: contrato para consultar etiqueta por código escaneado (API real en data/).
abstract class EtiquetaRepository {
  Future<Etiqueta> obtenerPorCodigo(String codigo);

  // Fix: POST /api/v1/etiqueta/{codigo}/porcentaje-instalacion (doc API).
  Future<void> actualizarPorcentajeInstalacion({
    required String codigo,
    required double porcentaje,
  });
}
