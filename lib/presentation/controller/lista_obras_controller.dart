import 'package:flutter/material.dart';

class Obra {
  final String direccion;
  final String referencia;
  final int estado;

  const Obra({
    required this.direccion,
    required this.referencia,
    required this.estado,
  });
}

class ListaObrasController extends ChangeNotifier {
  final TextEditingController buscarcontroller = TextEditingController();

  List<Obra>? obras;
  bool busy = false;

  ListaObrasController() {
    buscarcontroller.addListener(notifyListeners);
  }

  int get totalObras => obras?.length ?? 0;

  List<Obra> get obrasFiltradas {
    final todas = obras ?? [];
    final termino = buscarcontroller.text.trim().toLowerCase();
    if (termino.isEmpty) return todas;
    return todas
        .where(
          (obra) =>
              obra.direccion.toLowerCase().contains(termino) ||
              obra.referencia.toLowerCase().contains(termino),
        )
        .toList();
  }

  void clearSearch() {
    buscarcontroller.clear();
  }

  Future<void> cargarObras() async {
    busy = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    // Fix: datos de ejemplo con direcciones distintas; antes todas repetían "Connecta 80".
    obras = const [
      Obra(
        direccion: 'Connecta 80 - CRA 52 # 76-54',
        referencia: ' #0024',
        estado: 3,
      ),
      Obra(
        direccion: 'Torre Central Park - CL 100 # 19-54',
        referencia: ' #0025',
        estado: 3,
      ),
      Obra(
        direccion: 'Parque Central Tintal - CRA 96 # 23-80',
        referencia: ' #0026',
        estado: 1,
      ),
      Obra(
        direccion: 'Ciudadela Colsubsidio - KR 7 # 32-16',
        referencia: ' #0027',
        estado: 3,
      ),
      Obra(
        direccion: 'Conjunto Bavaria - CL 13 # 65-47',
        referencia: ' #0028',
        estado: 3,
      ),
      Obra(
        direccion: 'Edificio Horizonte - CRA 15 # 93-47',
        referencia: ' #0029',
        estado: 3,
      ),
      Obra(
        direccion: 'Proyecto Alameda - AV SUBA # 114-58',
        referencia: ' #0030',
        estado: 2,
      ),
      Obra(
        direccion: 'Torres del Parque - CL 26 # 13-45',
        referencia: ' #0031',
        estado: 2,
      ),
      Obra(
        direccion: 'Connecta 80 - CRA 52 # 76-54',
        referencia: ' #0032',
        estado: 1,
      ),
      Obra(
        direccion: 'Torre Central Park - CL 100 # 19-54',
        referencia: ' #0033',
        estado: 3,
      ),
      Obra(
        direccion: 'Parque Central Tintal - CRA 96 # 23-80',
        referencia: ' #0034',
        estado: 2,
      ),
      Obra(
        direccion: 'Ciudadela Colsubsidio - KR 7 # 32-16',
        referencia: ' #0035',
        estado: 1,
      ),
      Obra(
        direccion: 'Conjunto Bavaria - CL 13 # 65-47',
        referencia: ' #0036',
        estado: 3,
      ),
      Obra(
        direccion: 'Edificio Horizonte - CRA 15 # 93-47',
        referencia: ' #0037',
        estado: 3,
      ),
      Obra(
        direccion: 'Proyecto Alameda - AV SUBA # 114-58',
        referencia: ' #0038',
        estado: 1,
      ),
      Obra(
        direccion: 'Torres del Parque - CL 26 # 13-45',
        referencia: '#0039',
        estado: 0,
      ),
      Obra(
        direccion: 'Connecta 80 - CRA 52 # 76-54',
        referencia: ' #0040',
        estado: 1,
      ),
    ];

    busy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    buscarcontroller.dispose();
    super.dispose();
  }
}
