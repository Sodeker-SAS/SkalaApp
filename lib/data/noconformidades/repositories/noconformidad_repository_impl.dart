import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/estado_noconformidad.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/domian/repositories/detalles_remision/detalles_remision_detalles_repository.dart';
import 'package:skala/domian/repositories/noconformidad_repository.dart';

// Refactor: NC se registra escaneando OP de detalles remisión (fuente única).
class NoconformidadRepositoryImpl implements NoconformidadRepository {
  NoconformidadRepositoryImpl(this._detallesRepository);

  final DetallesRemisionDetallesRepository _detallesRepository;

  @override
  // Fix: lista vacía al abrir; las NC se agregan tras registrar (escanear + guardar).
  Future<List<Noconformidad>> fetchAll() async => const [];

  @override
  Future<Noconformidad?> obtenerPorOp(String op) async {
    final detalle = await _detallesRepository.obtenerPorOp(op);
    if (detalle == null) return null;
    return _mapear(detalle);
  }

  // Fix: mapea detalle → borrador de NC (obs/fotos se llenan en la pantalla de registro).
  Noconformidad _mapear(DetallesRemisionDetalles detalle) {
    final estadoCodigo = detalle.estado ?? EstadoNoconformidad.noResuelto.code;
    final marca = detalle.noconformidad?.trim();

    return Noconformidad(
      id: 'nc-${detalle.op}',
      referencia: 'v-instalacion',
      descripcion: detalle.descripcion,
      detalle: (marca != null && marca.isNotEmpty) ? marca : 'No conformidad',
      estado: EstadoNoconformidad.fromCode(estadoCodigo),
      op: detalle.op,
      articulos: detalle.articulos,
    );
  }
}
