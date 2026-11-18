import 'package:skala/domain/entities/instalacion.dart';

abstract class InstalacionRepository {
  Future<void> guardarInstalacion(Instalacion instalacion);

  Future<Instalacion?> leerInstalacion(String obra);

  // Fix: soporte para la purga por antigüedad (7 días, instalaciones al 100%).
  Future<void> marcarSincronizado(String obra);

  Future<List<String>> listarObrasGuardadas();

  Future<void> eliminar(String obra);
}
