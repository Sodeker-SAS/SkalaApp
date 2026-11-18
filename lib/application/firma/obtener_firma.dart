import 'package:skala/domain/entities/firma_digital.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/domain/repositories/firma_repository.dart';

// Fix: lectura por tipo; UI no toca SharedPreferences.
class ObtenerFirmaUseCase {
  ObtenerFirmaUseCase(this._repository);

  final FirmaRepository _repository;

  Future<FirmaDigital?> call(TipoFirmaRemision tipo) =>
      _repository.obtenerFirma(tipo);
}
