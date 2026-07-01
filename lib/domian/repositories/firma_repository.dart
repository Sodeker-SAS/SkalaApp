import 'package:skala/domian/entities/firma_digital.dart';

abstract class FirmaRepository {
  Future<void> guardarFirma(FirmaDigital firma);
}
