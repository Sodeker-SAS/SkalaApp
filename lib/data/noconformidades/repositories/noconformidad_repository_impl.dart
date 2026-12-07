import 'dart:typed_data';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_local_datasource.dart';
import 'package:skala/data/noconformidades/datasources/noconformidad_remote_datasource.dart';
import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';
import 'package:skala/domain/repositories/etiqueta_repository.dart';
import 'package:skala/domain/repositories/noconformidad_repository.dart';

class NoconformidadRepositoryImpl implements NoconformidadRepository {
  NoconformidadRepositoryImpl(
    this._etiquetaRepository,
    this._local,
    this._remote,
  );

  final EtiquetaRepository _etiquetaRepository;
  final NoconformidadLocalDatasource _local;
  final NoconformidadRemoteDatasource _remote;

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

  @override
  Future<void> enviar(
    Noconformidad item,
    List<SeguimientoAttachment> attachments,
  ) async {
    // Fix: descripcion = texto que escribe el usuario (campo observación).
    await _remote.enviarNoconformidad(
      productionOrder: item.displayOp,
      fecha: item.registeredAt ?? DateTime.now(),
      descripcion: item.observacion,
      attachments: attachments,
      pieces: item.pieces,
    );
    await _local.marcarSincronizado(item.op);
  }

  @override
  Future<void> marcarSincronizado(String op) => _local.marcarSincronizado(op);

  @override
  Future<void> eliminar(String op) => _local.eliminar(op);

  @override
  Future<Uint8List> leerImagenLocal(String ruta) =>
      _local.leerImagenLocal(ruta);

  Noconformidad _mapear(Etiqueta etiqueta) {
    return Noconformidad(
      id: 'nc-${etiqueta.codigoProducto}',
      referencia: 'v-instalacion',
      descripcion: etiqueta.tipoEtiqueta,
      detalle: 'No conformidad',
      estado: EstadoNoconformidad.noResuelto,
      op: etiqueta.codigoProducto,
      articulos: etiqueta.codigoProducto,
      // Fix: remisión de la etiqueta; la obra la completa el contexto (tab).
      codigoRemision: etiqueta.consecutivoRemision,
      // Fix: lo que se muestra como OP es orden_produccion, no codigo_producto.
      productionOrder: etiqueta.ordenProduccion,
      piece: etiqueta.pieza,
    );
  }
}
