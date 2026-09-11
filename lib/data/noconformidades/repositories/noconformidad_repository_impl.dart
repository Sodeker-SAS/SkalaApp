import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_local_datasource.dart';
import 'package:skala/domian/entities/estado_noconformidad.dart';
import 'package:skala/domian/entities/etiqueta.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/domian/repositories/etiqueta_repository.dart';
import 'package:skala/domian/repositories/noconformidad_repository.dart';

class NoconformidadRepositoryImpl implements NoconformidadRepository {
  NoconformidadRepositoryImpl(this._etiquetaRepository, this._local);

  final EtiquetaRepository _etiquetaRepository;
  final NoconformidadLocalDatasource _local;

  @override
  Future<List<Noconformidad>> fetchAll() => _local.fetchAll();

  @override
  Future<Noconformidad?> obtenerPorOp(String op) async {
    try {
      final etiqueta = await _etiquetaRepository.obtenerPorCodigo(op);
      return _mapear(etiqueta);
    } on ValidationException {
      return null;
    }
  }

  @override
  Future<void> guardar(Noconformidad item) => _local.guardar(item);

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
