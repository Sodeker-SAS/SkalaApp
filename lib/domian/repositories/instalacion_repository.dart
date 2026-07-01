import 'package:skala/domian/entities/instalacion.dart';

abstract class InstalacionRepository {
  Future<void> guardarInstalacion(Instalacion instalacion);

  Future<Instalacion?> leerInstalacion(String obra);
}
