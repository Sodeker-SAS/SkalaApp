import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/etiqueta_recepcion.dart';
import 'package:skala/domain/repositories/recepcion_remision_repository.dart';

class EnviarRecepcionEtiquetaUseCase {
  EnviarRecepcionEtiquetaUseCase(this._repository);

  final RecepcionRemisionRepository _repository;

  Future<void> call({
    required Etiqueta etiqueta,
    required int cantidadRecibida,
  }) async {
    if (cantidadRecibida < 0) {
      throw const ValidationException('Cantidad recibida inválida');
    }
    await _repository.enviarRecepcion(
      codigoRemision: etiqueta.consecutivoRemision,
      etiquetas: [
        EtiquetaRecepcion(
          codigoProducto: etiqueta.codigoProducto,
          cantidadRecibida: cantidadRecibida,
        ),
      ],
    );
  }
}
