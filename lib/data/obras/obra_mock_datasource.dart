import 'package:skala/domian/entities/obra.dart';

class ObraMockDatasource {
  Future<List<Obra>> fetchObras() async {
    return [
      Obra(
        obra: 'Connecta 80',
        direccion: 'CRA 52 # 76-54',
        referencia: ' #0024',
        estado: 3,
        fecha: DateTime.now(),
      ),
      Obra(
        obra: 'Torre Central Park',
        direccion: 'TCL 100 # 19-54',
        referencia: ' #0025',
        fecha: DateTime.now(),
        estado: 3,
      ),
      Obra(
        obra: 'Parque Central Tintal',
        direccion: 'CRA 96 # 23-80',
        fecha: DateTime.now(),
        referencia: ' #0026',
        estado: 1,
      ),
      Obra(
        obra: 'Ciudadela Colsubsidio',
        direccion: 'KR 7 # 32-16',
        fecha: DateTime(2026, 6, 19),
        referencia: ' #0027',
        estado: 3,
      ),
      Obra(
        obra: 'Conjunto Bavaria',
        direccion: 'CL 13 # 65-47',
        fecha: DateTime.now(),
        referencia: ' #0028',
        estado: 3,
      ),
      Obra(
        obra: 'Edificio Horizonte',
        direccion: 'CRA 15 # 93-47',
        fecha: DateTime(2022, 12, 1),
        referencia: ' #0029',
        estado: 3,
      ),
      Obra(
        obra: 'Proyecto Alameda',
        direccion: 'AV SUBA # 114-58',
        fecha: DateTime(2024, 1, 1),
        referencia: ' #0030',
        estado: 2,
      ),
      Obra(
        obra: 'Torres del Parque',
        direccion: 'CL 26 # 13-45',
        fecha: DateTime(2026, 1, 10),
        referencia: ' #0031',
        estado: 2,
      ),
      Obra(
        obra: 'Connecta 80',
        direccion: 'CRA 52 # 76-54',
        fecha: DateTime(2026, 2, 1),
        referencia: ' #0032',
        estado: 1,
      ),
      Obra(
        obra: 'Torre Central Park',
        direccion: 'CL 100 # 19-54',
        fecha: DateTime(2025, 1, 1),
        referencia: ' #0033',
        estado: 3,
      ),
      Obra(
        obra: 'Parque Central Tintal',
        direccion: 'CRA 96 # 23-80',
        fecha: DateTime(2020, 1, 1),
        referencia: ' #0034',
        estado: 2,
      ),
      Obra(
        obra: 'Ciudadela Colsubsidio',
        direccion: 'KR 7 # 32-16',
        fecha: DateTime(2022, 1, 1),
        referencia: ' #0035',
        estado: 1,
      ),
      Obra(
        obra: 'Conjunto Bavaria',
        direccion: 'CL 13 # 65-47',
        fecha: DateTime(2021, 1, 1),
        referencia: ' #0036',
        estado: 3,
      ),
      Obra(
        obra: 'Edificio Horizonte',
        direccion: 'CRA 15 # 93-47',
        fecha: DateTime(2023, 1, 6),
        referencia: ' #0037',
        estado: 3,
      ),
      Obra(
        obra: 'Proyecto Alameda',
        direccion: 'AV SUBA # 114-58',
        fecha: DateTime(2024, 1, 1),
        referencia: ' #0038',
        estado: 1,
      ),
      Obra(
        obra: 'Torres del Parque',
        direccion: 'CL 26 # 13-45',
        fecha: DateTime(2024, 12, 25),
        referencia: '#0039',
        estado: 0,
      ),
      Obra(
        obra: 'Connecta 80',
        direccion: 'CRA 52 # 76-54',
        fecha: DateTime(2024, 1, 1),
        referencia: ' #0040',
        estado: 1,
      ),
    ];
  }
}
