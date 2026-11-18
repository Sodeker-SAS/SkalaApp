import 'package:skala/application/noconformidades/noconformidades_change_signal.dart';

// Fix: singleton sin dependencias (lo usan noconformidades y network
// composition sin crear imports circulares).
final noconformidadesChangeSignal = NoconformidadesChangeSignal();
