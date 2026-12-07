import 'package:intl/intl.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/domain/entities/remision.dart';

/// Fix: mapper estilo SicotApp; JSON /remisiones → Remision sin tumbar la lista.
class RemisionMapper {
  // Fix: API usa yyyy-MM-dd (ej. "2026-09-07").
  static final List<DateFormat> _fechaFormats = [
    DateFormat('yyyy-MM-dd'),
    DateFormat('yyyy-MM-dd HH:mm:ss'),
    DateFormat('dd/MM/yyyy'),
    DateFormat('MM/dd/yyyy'),
  ];

  static List<Remision> fromJsonList(List<dynamic> data) {
    final result = <Remision>[];

    for (final item in data) {
      try {
        if (item is! Map) continue;
        result.add(fromJson(Map<String, dynamic>.from(item)));
      } catch (e, stackTrace) {
        // Fix: una remisión inválida no tumba todo el listado.
        AppLogger.instance.warning(
          'Remisión omitida por mapeo inválido',
          tag: 'Remisiones',
        );
        AppLogger.instance.error(
          'Error mapeando remisión',
          error: e,
          stackTrace: stackTrace,
          tag: 'Remisiones',
        );
      }
    }
    return result;
  }

  static Remision fromJson(Map<String, dynamic> json) {
    return Remision(
      // Fix: consecutivo del API = código mostrado en el listado.
      codigoRemision: _asString(json['consecutivo']),
      fechaRemision: _parseDate(json['fecha']),
      estadoRemision: _asEstadoCode(json['estado']),
      // Fix: nombre_obra viene en /remisiones?identificacion_conductor=; el
      // tab GENERAL lo necesita cuando no hay Obra real (ver app_go.dart).
      nombreObra: _asString(json['nombre_obra']),
      direccionObra: _asString(json['direccion_obra']),
    );
  }

  static String _asString(Object? value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  // Fix: API/mock envían estado int 0..5 (borrador..recibidoobra); parseo sin remapear.
  static int _asEstadoCode(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    final parsed = int.tryParse(value?.toString().trim() ?? '');
    if (parsed != null) return parsed;
    AppLogger.instance.warning(
      'estado remisión no parseable: "$value"',
      tag: 'Remisiones',
    );
    return EstadoRemision.creado.code;
  }

  static DateTime _parseDate(Object? value) {
    final raw = _asString(value);
    if (raw.isEmpty) {
      AppLogger.instance.warning('fecha remisión vacía', tag: 'Remisiones');
      return DateTime.fromMillisecondsSinceEpoch(0);
    }

    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso;

    for (final format in _fechaFormats) {
      try {
        return format.parseStrict(raw);
      } catch (_) {
        // Probar el siguiente formato.
      }
    }

    AppLogger.instance.warning(
      'fecha remisión no parseable: "$raw"',
      tag: 'Remisiones',
    );
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
