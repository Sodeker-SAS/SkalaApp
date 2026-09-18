/// Datos con los que un usuario con sesión se identifica ante el servicio push.
class PushUser {
  const PushUser({required this.externalId, required this.tags});

  final String externalId;
  final Map<String, String> tags;
}
