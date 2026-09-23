class AppNotificaciones {
  const AppNotificaciones({
    required this.id,
    required this.title,
    required this.body,
    required this.receivedAt,
    this.data = const {},
    this.readAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime receivedAt;
  final Map<String, String> data;
  final DateTime? readAt;

  bool get isRead => readAt != null;

  String get codigoRemision => data['codigo_remision']?.trim() ?? '';

  bool isExpired(DateTime now, Duration retention) {
    final read = readAt;
    return read != null && now.difference(read) > retention;
  }

  AppNotificaciones markRead(DateTime when) => AppNotificaciones(
    id: id,
    title: title,
    body: body,
    receivedAt: receivedAt,
    data: data,
    readAt: readAt ?? when,
  );
}
