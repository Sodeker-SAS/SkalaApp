import 'package:intl/intl.dart';

// Fix: toString() mostraba decimales y sin puntos de mil/millón; la UI de valor lo requiere.
final _numeroSinDecimales = NumberFormat('#,##0', 'es_CO');

String formatearMonedaSinDecimales(num valor) =>
    '\$ ${_numeroSinDecimales.format(valor)}';
