import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/etiqueta_recepcion.dart';
import 'package:skala/domain/repositories/recepcion_remision_repository.dart';

class EnviarRecepcionRemisionUseCase {
  EnviarRecepcionRemisionUseCase(this._repository);

  final RecepcionRemisionRepository _repository;

  Future<void> call({
    required String codigoRemision,
    required List<DetallesRemisionDetalles> detalles,
    required Map<String, String> recibidoPorOp,
    // Fix: antes solo iba en memoria; ahora viaja en POST /recepcion.
    String observacion = '',
  }) {
    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }

    final etiquetas = detalles
        .map(
          (d) => EtiquetaRecepcion(
            // Fix: codigo_producto real (antes orden_produccion: el backend
            // no encontraba la etiqueta y las cantidades quedaban en 0).
            codigoProducto: d.recepcionKey,
            cantidadRecibida:
                int.tryParse(recibidoPorOp[d.recepcionKey] ?? '') ?? 0,
          ),
        )
        .toList();

    if (etiquetas.isEmpty) {
      throw const ValidationException('No hay artículos para enviar');
    }

    return _repository.enviarRecepcion(
      codigoRemision: codigo,
      etiquetas: etiquetas,
      observacion: observacion.trim(),
    );
  }
}
