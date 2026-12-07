// Fix: adjunto de un seguimiento del backend; se muestra por url (no base64).
class SeguimientoAdjunto {
  const SeguimientoAdjunto({
    required this.code,
    required this.name,
    required this.url,
  });

  final int code;
  final String name;
  final String url;
}
