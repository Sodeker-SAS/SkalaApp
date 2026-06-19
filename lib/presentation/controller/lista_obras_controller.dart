import 'package:flutter/material.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/estado_remision.dart';

class ListaObrasController extends ChangeNotifier {
  final TextEditingController buscarcontroller = TextEditingController();
  // Fix: controller dedicado para mostrar la fecha como texto del campo.
  final TextEditingController fechaController = TextEditingController();

  List<Obra>? obras;
  bool busy = false;
  //List<EstadoRemision> estadosSeleccionados = [];
  EstadoRemision? estadoSeleccionado;

  ListaObrasController() {
    buscarcontroller.addListener(notifyListeners);
  }

  int get totalObras => obras?.length ?? 0;

  List<Obra> get obrasFiltradas {
    final todas = obras ?? [];
    final termino = buscarcontroller.text.trim().toLowerCase();

    bool mismaFecha(DateTime a, DateTime b) {
      return a.year == b.year && a.month == b.month && a.day == b.day;
    }

    Iterable<Obra> resultado = todas;
    if (termino.isNotEmpty) {
      resultado = resultado.where(
        (obra) =>
            obra.direccion.toLowerCase().contains(termino) ||
            obra.referencia.toLowerCase().contains(termino),
      );
    }
    if (estadoSeleccionado != null) {
      resultado = resultado.where(
        (obra) => (EstadoRemision.fromCode(obra.estado) == estadoSeleccionado),
      );
    }
    if (fechaSeleccionada != null) {
      resultado = resultado.where(
        (obra) => mismaFecha(obra.fecha, fechaSeleccionada!),
      );
    }
    return resultado.toList();
  }

  // Fix: filtro por estado en capa presentation/controller; la UI solo delega el toggle.
  void setEstadosSeleccionados(EstadoRemision? estados) {
    estadoSeleccionado = estados;
    notifyListeners();
  }

  void clearSearch() {
    buscarcontroller.clear();
  }

  Future<void> cargarObras() async {
    busy = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 300));
    // Fix: datos de ejemplo con direcciones distintas; antes todas repetían "Connecta 80".
    obras = [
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

    busy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    buscarcontroller.dispose();
    fechaController.dispose();
    super.dispose();
  }

  // Fix: estado de filtro por fecha; fechaController muestra el valor en el TextField.
  DateTime? fechaSeleccionada;

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year}';
  }

  void setFechaSeleccionada(DateTime? fecha) {
    fechaSeleccionada = fecha;
    if (fecha != null) {
      fechaController.text = _formatearFecha(fecha);
    }
    notifyListeners();
  }

  void clearFechaSeleccionada() {
    fechaSeleccionada = null;
    fechaController.clear();
    notifyListeners();
  }
}
