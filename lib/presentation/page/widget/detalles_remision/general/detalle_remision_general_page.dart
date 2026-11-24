import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/domain/entities/firma_digital.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/page/widget/detalles_remision/general/general_firma_field_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/general/general_info_card.dart';
import 'package:skala/presentation/page/widget/detalles_remision/general/general_info_row.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_remision_ui.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/utils/moneda_format_utils.dart';

class DetalleRemisionGeneralPage extends StatefulWidget {
  const DetalleRemisionGeneralPage({
    super.key,
    required this.obra,
    required this.remision,
    required this.estadoRemision,
    required this.detalleRemisionGeneral,
    this.firmaTransportado,
    this.firmaRecibida,
    this.onFirmarTransportado,
  });
  final Obra obra;
  final Remision remision;
  // Fix: código de estado vigente (se actualiza tras firmas/recepción).
  final int estadoRemision;
  final DetalleRemisionGeneral detalleRemisionGeneral;
  final FirmaDigital? firmaTransportado;
  final FirmaDigital? firmaRecibida;
  // Fix: abre la captura de firma; solo aplica al campo "TRANSPORTADO POR".
  final Future<void> Function()? onFirmarTransportado;
  @override
  State<DetalleRemisionGeneralPage> createState() =>
      _DetalleRemisionGeneralPageState();
}

class _DetalleRemisionGeneralPageState
    extends State<DetalleRemisionGeneralPage> {
  // Fix: fromCode lanza ArgumentError con códigos desconocidos; no romper la UI.
  EstadoRemision? _estadoRemision(int code) {
    try {
      return EstadoRemision.fromCode(code);
    } on ArgumentError {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final estado = _estadoRemision(widget.estadoRemision);
    return SingleChildScrollView(
      child: Column(
        children: [
          InfoCard(
            icon: Icons.info,
            title: 'INFORMACION GENERAL',
            rows: [
              InfoRow(
                icon: Icons.info,
                text: 'ESTADO',
                // Fix: mostraba el conductor; ahora el estado de la remisión.
                value: estado != null
                    ? estadoRemisionLabel(estado)
                    : 'SIN ESTADO',
                color: AppColors.secondary,
                // Fix: solo el texto con el color del estado (como el listado).
                valueColor: estado != null
                    ? EstadoColorUtils.colorEstadoRemision(estado)
                    : null,
              ),
              InfoRow(
                icon: Icons.location_city,
                text: 'OBRA',
                value: widget.obra.nombreobra,
                color: AppColors.secondary,
              ),
              InfoRow(
                icon: Icons.location_on_outlined,
                text: 'DIRECCIÓN',
                // Fix: desde notificación la remisión llega sin dirección; usar la del encabezado.
                value: widget.remision.direccionObra.isNotEmpty
                    ? widget.remision.direccionObra
                    : widget.detalleRemisionGeneral.direccion,
                color: AppColors.secondary,
              ),
              InfoRow(
                icon: Icons.calendar_month,
                text: 'FECHA',
                // Fix: fecha desconocida (epoch 0, ej. push sin fecha_remision) → "—" en vez de hoy.
                value: widget.remision.fechaRemision.millisecondsSinceEpoch == 0
                    ? '—'
                    : formatearFechaSinHora(widget.remision.fechaRemision),
                color: AppColors.secondary,
              ),
              // Fix: valor con puntos de mil/millón y sin decimales (antes toString crudo).
              InfoRow(
                icon: Icons.attach_money,
                text: 'VALOR',
                value: formatearMonedaSinDecimales(
                  widget.detalleRemisionGeneral.valor,
                ),
                color: AppColors.secondary,
              ),
            ],
          ),
          InfoCard(
            title: 'INFORMACION ENTREGA',
            icon: Icons.delivery_dining,
            rows: [
              InfoRow(
                icon: Icons.local_shipping,
                text: 'TRANSPORTADORA',
                value: widget.detalleRemisionGeneral.transportadora,
                color: AppColors.secondary,
              ),
              InfoRow(
                icon: Icons.person,
                text: 'CONDUCTOR',
                value: widget.detalleRemisionGeneral.conductor,
                color: AppColors.secondary,
              ),
              InfoRow(
                icon: Icons.pin,
                text: 'PLACAS VEHÍCULO',
                value: widget.detalleRemisionGeneral.placa,
                color: AppColors.secondary,
              ),
              InfoRow(
                icon: Icons.security,
                text: 'SELLO DE SEGURIDAD',
                value: widget.detalleRemisionGeneral.selloSeguridad,
                color: AppColors.secondary,
              ),
            ],
          ),
          InfoCard(
            icon: Icons.draw,
            title: 'FIRMAS',
            children: [
              // Fix: 1.ª firma del botón FIRMAR → TRANSPORTADO POR.
              GeneralFirmaFieldPage(
                label: 'TRANSPORTADO POR',
                // Fix: nombre del conductor desde encabezado.conductor.
                signerName: widget.detalleRemisionGeneral.conductor,
                firma: widget.firmaTransportado,
                onFirmar: widget.onFirmarTransportado,
              ),
              const SizedBox(height: 10),
              // Fix: 2.ª firma del mismo botón → RECIBIDO POR.
              GeneralFirmaFieldPage(
                label: 'RECIBIDO POR',
                firma: widget.firmaRecibida,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
