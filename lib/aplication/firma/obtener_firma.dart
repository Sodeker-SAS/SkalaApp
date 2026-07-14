import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';
import 'package:skala/domian/repositories/firma_repository.dart';

// Fix: lectura por tipo; UI no toca SharedPreferences.
class ObtenerFirmaUseCase {
  ObtenerFirmaUseCase(this._repository);

  final FirmaRepository _repository;

  Future<FirmaDigital?> call(TipoFirmaRemision tipo) =>
      _repository.obtenerFirma(tipo);
}
