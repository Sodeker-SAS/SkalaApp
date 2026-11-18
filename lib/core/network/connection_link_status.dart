/// Fix: estados de enlace para icono UI (sin mezclar con lógica HTTP/SQL).
enum ConnectionLinkStatus {
  /// Sin interfaz de red.
  offline,

  /// Hay red pero se está usando cache o hay pendientes de envío.
  degraded,

  /// Red disponible y sin fallback de cache activo.
  online,
}
