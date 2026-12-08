/// Argumentos de la ruta de unidades. [contractItemId] null = «Sin
/// referencia»; [preselectedKey] (OP-P{pieza}) llega desde el QR.
class UnidadesReferenciaRouteArgs {
  const UnidadesReferenciaRouteArgs({
    required this.obraCode,
    required this.contractItemId,
    required this.title,
    this.subtitle,
    this.preselectedKey,
  });

  static const path = '/instalar_referencia';

  final String obraCode;
  final int? contractItemId;
  final String title;
  final String? subtitle;
  final String? preselectedKey;
}
