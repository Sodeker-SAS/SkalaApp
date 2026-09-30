import 'package:skala/domain/entities/obra.dart';

// Fix: contrato de datos en dominio; la implementación (mock/API) va en data/ (paso 3).
abstract class ObraRepository {
  Future<List<Obra>> fetchObras();

  // Fix: obras en cache con esa dirección/ciudad (para ubicar la obra de una
  // remisión abierta desde notificación, que solo trae el código).
  Future<List<Obra>> findCachedByAddress({
    required String address,
    String city = '',
  });
}
