import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domian/entities/estado_noconformidad.dart';
import 'package:skala/domian/entities/etiqueta.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/domian/repositories/etiqueta_repository.dart';
import 'package:skala/domian/repositories/noconformidad_repository.dart';

// Refactor: NC se registra escaneando el código de etiqueta (GET /api/v1/etiqueta/{codigo});
// antes buscaba en el cache de la última remisión abierta, lo cual fallaba si
// esa remisión no era la del código escaneado (o si el cache estaba vacío).
class NoconformidadRepositoryImpl implements NoconformidadRepository {
  NoconformidadRepositoryImpl(this._etiquetaRepository);

  final EtiquetaRepository _etiquetaRepository;

  @override
  // Fix: lista vacía al abrir; las NC se agregan tras registrar (escanear + guardar).
  Future<List<Noconformidad>> fetchAll() async => const [];

  @override
  Future<Noconformidad?> obtenerPorOp(String op) async {
    try {
      final etiqueta = await _etiquetaRepository.obtenerPorCodigo(op);
      return _mapear(etiqueta);
    } on ValidationException {
      // Fix: 404 del API = etiqueta no encontrada; mismo contrato de antes (null),
      // el controller ya muestra 'No se encontró un detalle con ese código'.
      return null;
    }
  }

  // Fix: mapea etiqueta → borrador de NC (obs/fotos se llenan en la pantalla de registro).
  Noconformidad _mapear(Etiqueta etiqueta) {
    return Noconformidad(
      id: 'nc-${etiqueta.codigoProducto}',
      referencia: 'v-instalacion',
      descripcion: etiqueta.tipoEtiqueta,
      detalle: 'No conformidad',
      estado: EstadoNoconformidad.noResuelto,
      op: etiqueta.codigoProducto,
      articulos: etiqueta.codigoProducto,
    );
  }
}
