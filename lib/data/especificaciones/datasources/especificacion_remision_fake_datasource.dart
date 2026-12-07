import 'package:skala/data/especificaciones/datasources/especificacion_remision_datasource.dart';
import 'package:skala/domain/entities/especificacion_remision.dart';

class EspecificacionRemisionFakeDatasource
    implements EspecificacionRemisionDatasource {
  const EspecificacionRemisionFakeDatasource();

  static const _fakeSpecification = EspecificacionRemision(
    reference: 'V1',
    glass: 'Templado 6 mm incoloro',
    length: '1500',
    width: '1200',
    aluminumColor: 'Negro mate',
    quantity: 4,
    installationPercentage: 30,
  );

  @override
  Future<List<EspecificacionRemision>> fetchSpecifications({
    String? obraCode,
    String? remissionCode,
  }) async {
    return const [_fakeSpecification];
  }
}
