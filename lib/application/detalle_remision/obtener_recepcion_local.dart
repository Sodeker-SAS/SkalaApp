import 'package:skala/domian/entities/recepcion_registrada.dart';
import 'package:skala/domian/repositories/recepcion_remision_repository.dart';

/// Fix: lee recepción ya guardada en local (offline o post-firma) para bloquear reedición.
class ObtenerRecepcionLocalUseCase {
  ObtenerRecepcionLocalUseCase(this._repository);

  final RecepcionRemisionRepository _repository;

  Future<RecepcionRegistrada?> call(String codigoRemision) {
    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) return Future.value(null);
    return _repository.leerRegistrada(codigo);
  }
}
