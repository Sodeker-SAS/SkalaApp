import 'package:skala/domian/entities/listado_estructuras.dart';
import 'package:skala/domian/repositories/instalacion_repository.dart';
import 'package:skala/domian/repositories/listado_estructura_repository.dart';

class CargarListasObras {
  CargarListasObras(this._repository, this._instalacionRepository);

  final ListadoEstructuraRepository _repository;
  final InstalacionRepository _instalacionRepository;

  // Fix: el anillo del listado usaba solo el % del mock; se sobrescribe con el
  // avance persistido en instalación (misma clave obra/referencia que Instalar).
  Future<List<ListadoEstructuras>> call() async {
    final listado = await _repository.fetchListadoEstructuras();
    final conAvance = <ListadoEstructuras>[];

    for (final item in listado) {
      final guardado = await _instalacionRepository.leerInstalacion(
        item.referencia,
      );
      if (guardado != null) {
        conAvance.add(
          item.copyWith(porcentajeInstalacion: guardado.porcentaje),
        );
      } else {
        conAvance.add(item);
      }
    }

    return conAvance;
  }
}
