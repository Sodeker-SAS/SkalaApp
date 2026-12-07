import 'package:intl/intl.dart';

final _dateFormat = DateFormat('d MMM y', 'es');
final _timeFormat = DateFormat('hh:mm a', 'es');

// Fix: formato de la tarjeta, p. ej. "23 SEPT 2026 · 07:02 A. M.".
String formatNotificationDate(DateTime value) {
  final date = _dateFormat.format(value).replaceAll('.', '').toUpperCase();
  final time = _timeFormat.format(value).toUpperCase();
  return '$date · $time';
}
