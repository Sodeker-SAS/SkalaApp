/// Argumentos de la ruta de unidades. [contractItemId] null = «Sin
/// referencia»; [preselectedKey] (OP-P{pieza}) llega desde el QR.
/// [notReceived]: piezas de la referencia sin recibir en obra según el
/// listado de referencias (incluye las aún no remitidas, que /piezas no trae).
class UnidadesReferenciaRouteArgs {
  const UnidadesReferenciaRouteArgs({
    required this.obraCode,
    required this.contractItemId,
    required this.title,
    this.subtitle,
    this.preselectedKey,
    this.notReceived = 0,
  });

  static const path = '/instalar_referencia';

  final String obraCode;
  final int? contractItemId;
  final String title;
  final String? subtitle;
  final String? preselectedKey;
  final int notReceived;
}
