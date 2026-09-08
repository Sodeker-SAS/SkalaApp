import 'package:skala/domian/entities/etiqueta.dart';

/// Fix: contrato para consultar etiqueta por código escaneado (API real en data/).
abstract class EtiquetaRepository {
  Future<Etiqueta> obtenerPorCodigo(String codigo);
}
