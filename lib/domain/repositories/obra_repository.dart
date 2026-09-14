import 'package:skala/domain/entities/obra.dart';

// Fix: contrato de datos en dominio; la implementación (mock/API) va en data/ (paso 3).
abstract class ObraRepository {
  Future<List<Obra>> fetchObras();
}
