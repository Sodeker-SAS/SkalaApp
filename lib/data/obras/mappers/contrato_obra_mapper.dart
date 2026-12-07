import 'package:intl/intl.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/estado_obra.dart';
import 'package:skala/domain/entities/obra.dart';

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
    var loggedSample = false;
    var sinConsecutivo = 0;

    for (final item in data) {
      try {
        if (item is! Map) continue;
        final map = Map<String, dynamic>.from(item);
        // Fix: un sample para diagnosticar consecutivo null del API.
        if (!loggedSample) {
          loggedSample = true;
          AppLogger.instance.info('Sample contrato JSON: $map', tag: 'Obras');
        }
        final obra = fromJson(map);
        if (obra.referencia.trim().isEmpty) sinConsecutivo++;
        result.add(obra);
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
    if (sinConsecutivo > 0) {
      AppLogger.instance.warning(
        'Contratos sin consecutivo: $sinConsecutivo de ${result.length}',
        tag: 'Obras',
      );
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

    // Fix: API a veces manda consecutivo null; probar alias y valores en string.
    final consecutivoRaw = _firstNonEmpty([
      json['consecutivo'],
      json['CodigoContrato'], // Fix: alias real del API (ajustar con el sample).
      json['consecutivo_obra'],
      json['codigo_contrato'],
      json['codigo'],
      json['id'],
    ]);
    final consecutivo = _asString(consecutivoRaw);

    return Obra(
      nombreobra: _asString(json['nombre_obra']),
      direccion: direccionCompleta,
      referencia: consecutivo,
      fechaCreacion: _parseDate(json['fecha_creacion']),
      estado: estadoFinal,
      // Fix: antes solo quedaba embebida en direccionCompleta; ahora también
      // se conserva sola para persistirla en su propia columna SQLite.
      ciudad: ciudad,
      // Fix: se conserva para filtrar obras sin remisiones asignadas.
      totalRemisiones: _asInt(json['total_remisiones']),
    );
  }

  static Object? _firstNonEmpty(List<Object?> values) {
    for (final value in values) {
      if (value == null) continue;
      final text = value.toString().trim();
      if (text.isEmpty || text.toLowerCase() == 'null') continue;
      return value;
    }
    return null;
  }

  static String _asString(Object? value) {
    if (value == null) return '';
    return value.toString().trim();
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(_asString(value)) ?? 0;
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
