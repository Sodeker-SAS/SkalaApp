import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/repositories/firma_repository.dart';

class GuardarFirmaUseCase {
  GuardarFirmaUseCase(this._repository);

  final FirmaRepository _repository;

  Future<void> call(FirmaDigital firma) => _repository.guardarFirma(firma);
}
