import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';

class InfoEstructuraMockDatasource {
  Future<List<DetalleRemisionGeneral>> fetchInfoEstructura() async {
    return [
      DetalleRemisionGeneral(
        fecha: DateTime.now(),
        codigoObra: 1234567890,
        ciudad: 'Bogotá, d.c - Bogotá, d.c',
        direccion: 'arrera 13 bis # 43-23',
        conductor: 'Juan Perez',
        transportadora: 'opl',
        placa: 'ABC-123',
        selloSeguridad: 00307,
        valor: 100000,
      ),
    ];
  }
}
