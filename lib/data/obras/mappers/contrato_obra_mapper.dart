import 'package:intl/intl.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/estado_obra.dart';
import 'package:skala/domian/entities/obra.dart';

/// Fix: mapper al estilo SicotApp; JSON /contratos → Obra sin tumbar la lista.
class ContratoObraMapper {
  // Fix: API usa yyyy-MM-dd (ej. "2026-09-04"); se dejan formatos de respaldo.
  static final List<DateFormat> _fechaFormats = [
    DateFormat('yyyy-MM-dd'),
    DateFormat('yyyy-MM-dd HH:mm:ss'),
    DateFormat('dd/MM/yyyy'),
    DateFormat('MM/dd/yyyy'),
  ];

  static List<Obra> fromJsonList(List<dynamic> data) {
    final result = <Obra>[];

    for (final item in data) {
      try {
        if (item is! Map) continue;
        result.add(fromJson(Map<String, dynamic>.from(item)));
      } catch (e, stackTrace) {
        // Fix: un contrato inválido no tumba todo el listado.
        AppLogger.instance.warning(
          'Contrato omitido por mapeo inválido',
          tag: 'Obras',
        );
        AppLogger.instance.error(
          'Error mapeando contrato',
          error: e,
          stackTrace: stackTrace,
          tag: 'Obras',
        );
      }
    }
    return result;
  }

  static Obra fromJson(Map<String, dynamic> json) {
    final direccion = _asString(json['direccion']);
    final ciudad = _asString(json['ciudad']);
    final direccionCompleta = [
      direccion,
      if (ciudad.isNotEmpty) ciudad,
    ].join(', ');

    final estadoApi = _asString(json['estado']);
    final estado = EstadoObra.fromApiEstado(estadoApi).code;
    // Fix: si el enum no reconoce el valor, conserva el string del API.
    final estadoFinal = estado.isEmpty ? estadoApi.toUpperCase() : estado;

    // Fix: consecutivo vacío → "Contrato sin consecutivo"; aceptar alias del API.
    final consecutivo = _asString(
      json['consecutivo'] ?? json['consecutivo_obra'] ?? json['id'],
    );
    if (consecutivo.isEmpty) {
      AppLogger.instance.warning(
        'Contrato sin consecutivo en JSON keys=${json.keys.toList()}',
        tag: 'Obras',
      );
    }

    return Obra(
      nombreobra: _asString(json['nombre_obra']),
      direccion: direccionCompleta,
      referencia: consecutivo,
      fechaCreacion: _parseDate(json['fecha_creacion']),
      estado: estadoFinal,
    );
  }

  static String _asString(Object? value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  static DateTime _parseDate(Object? value) {
    final raw = _asString(value);
    if (raw.isEmpty) {
      AppLogger.instance.warning('fecha_creacion vacía', tag: 'Obras');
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
      'fecha_creacion no parseable: "$raw"',
      tag: 'Obras',
    );
    return DateTime.fromMillisecondsSinceEpoch(0);
  }
}
