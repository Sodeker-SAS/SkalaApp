import 'package:skala/domain/entities/tipo_firma_remision.dart';

class FirmaRegistrada {
  const FirmaRegistrada({
    required this.codigoRemision,
    required this.tipo,
    required this.firmaB64,
    required this.fecha,
    this.syncedAt,
  });

  final String codigoRemision;
  final TipoFirmaRemision tipo;
  final String firmaB64;
  final DateTime fecha;
  final DateTime? syncedAt;
}
