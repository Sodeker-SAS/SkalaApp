import 'package:skala/domian/entities/remision.dart';

class RemisionMockDatasource {
  Future<List<Remision>> fetchRemisiones() async {
    return [
      Remision(
        codigoRemision: 7701103710614,
        fechaRemision: DateTime(2026, 6, 22),
        estadoRemision: 1,
      ),
    ];
  }
}
