import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/utils/moneda_format_utils.dart';

class DetalleRemisionGeneralPage extends StatefulWidget {
  const DetalleRemisionGeneralPage({
    super.key,
    required this.obra,
    required this.remision,
    required this.detalleRemisionGeneral,
    this.firmaTransportado,
    this.firmaRecibida,
  });
  final Obra obra;
  final Remision remision;
  final DetalleRemisionGeneral detalleRemisionGeneral;
  final FirmaDigital? firmaTransportado;
  final FirmaDigital? firmaRecibida;
  @override
  State<DetalleRemisionGeneralPage> createState() =>
      _DetalleRemisionGeneralPageState();
}

class _DetalleRemisionGeneralPageState
    extends State<DetalleRemisionGeneralPage> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _InfoCard(
            icon: Icons.info,
            title: 'INFORMACION GENERAL',
            rows: [
              _InfoRow(
                icon: Icons.numbers,
                text: 'CÓDIGO OBRA',
                value: widget.obra.referencia.toString(),
                color: AppColors.secondary,
              ),
              _InfoRow(
                icon: Icons.location_city,
                text: 'OBRA',
                value: widget.obra.nombreobra,
                color: AppColors.secondary,
              ),
              _InfoRow(
                icon: Icons.location_on_outlined,
                text: 'DIRECCIÓN',
                value: widget.obra.direccion,
                color: AppColors.secondary,
              ),
              _InfoRow(
                icon: Icons.calendar_month,
                text: 'FECHA',
                value: formatearFechaSinHora(widget.remision.fechaRemision),
                color: AppColors.secondary,
              ),
              // Fix: valor con puntos de mil/millón y sin decimales (antes toString crudo).
              _InfoRow(
                icon: Icons.attach_money,
                text: 'VALOR',
                value: formatearMonedaSinDecimales(
                  widget.detalleRemisionGeneral.valor,
                ),
                color: AppColors.secondary,
              ),
            ],
          ),
          _InfoCard(
            title: 'INFORMACION ENTREGA',
            icon: Icons.delivery_dining,
            rows: [
              _InfoRow(
                icon: Icons.local_shipping,
                text: 'TRANSPORTADORA',
                value: widget.detalleRemisionGeneral.transportadora,
                color: AppColors.secondary,
              ),
              _InfoRow(
                icon: Icons.person,
                text: 'CONDUCTOR',
                value: widget.detalleRemisionGeneral.conductor,
                color: AppColors.secondary,
              ),
              _InfoRow(
                icon: Icons.pin,
                text: 'PLACAS VEHÍCULO',
                value: widget.detalleRemisionGeneral.placa,
                color: AppColors.secondary,
              ),
              _InfoRow(
                icon: Icons.security,
                text: 'SELLO DE SEGURIDAD',
                value: widget.detalleRemisionGeneral.selloSeguridad,
                color: AppColors.secondary,
              ),
            ],
          ),
          _InfoCard(
            icon: Icons.draw,
            title: 'FIRMAS',
            children: [
              // Fix: 1.ª firma del botón FIRMAR → TRANSPORTADO POR.
              _FirmaField(
                label: 'TRANSPORTADO POR',
                firma: widget.firmaTransportado,
              ),
              const SizedBox(height: 10),
              // Fix: 2.ª firma del mismo botón → RECIBIDO POR.
              _FirmaField(label: 'RECIBIDO POR', firma: widget.firmaRecibida),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String text;
  final String value;
  final Color color;
  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final valueText = value.isEmpty ? '' : value;
    final textColor = AppColors.textBlack;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.secondary.withValues(alpha: 0.08),
            borderRadius: AppBorderRadius.circular,
          ),
          child: Icon(icon, size: 18, color: AppColors.secondary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                style: TextStyle(
                  fontSize: 12 * fontScale,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                valueText,
                style: TextStyle(
                  fontSize: 12 * fontScale,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    this.rows = const [],
    this.children = const [],
  });
  final IconData icon;
  final String title;
  final List<_InfoRow> rows;
  // Fix: contenido custom (p. ej. campos de firma) dentro del mismo card.
  final List<Widget> children;

  List<Widget> _buildBodyChildren() {
    if (children.isNotEmpty) return children;

    return [
      for (var i = 0; i < rows.length; i++) ...[
        rows[i],
        if (i < rows.length - 1) const SizedBox(height: 10),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final headerColor = AppColors.secondary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 11, right: 11),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: AppBorderRadius.circular,
            boxShadow: [
              BoxShadow(
                color: AppColors.secondary.withValues(alpha: 0.1),
                blurRadius: 5,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5),
                    topRight: Radius.circular(5),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: AppBorderRadius.circular,
                      ),
                      child: Icon(icon, size: 18, color: headerColor),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textBlack,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _buildBodyChildren(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FirmaField extends StatelessWidget {
  const _FirmaField({required this.label, this.firma});

  final String label;
  final FirmaDigital? firma;

  // Fix: medidas y decoración compartidas para que los campos sean idénticos.
  static const double _fieldHeight = 220;
  static const EdgeInsets _padding = EdgeInsets.fromLTRB(16, 16, 16, 12);
  static const BorderRadius _borderRadius = AppBorderRadius.circular;

  static BoxDecoration _decoration() => BoxDecoration(
    color: AppColors.background,
    borderRadius: _borderRadius,
    border: Border.all(color: AppColors.textGrey.withValues(alpha: 0.25)),
  );

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final imagenFirma = _imagenDesdeFirma(firma);
    return Center(
      child: Container(
        width: 500,
        height: _fieldHeight,
        padding: _padding,
        decoration: _decoration(),
        child: Column(
          children: [
            Expanded(
              child: imagenFirma != null
                  ? Image.memory(
                      imagenFirma,
                      fit: BoxFit.contain,
                      gaplessPlayback: true,
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.gesture_outlined,
                          size: 36 * fontScale,
                          color: AppColors.textGrey,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'SIN FIRMA',
                          style: TextStyle(
                            fontSize: 14 * fontScale,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14 * fontScale,
                color: AppColors.textBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Fix: decodificar base64 solo en presentation; data solo persiste el string.
  static Uint8List? _imagenDesdeFirma(FirmaDigital? firma) {
    final base64Png = firma?.base64Png;
    if (base64Png == null || base64Png.isEmpty) return null;
    try {
      return base64Decode(base64Png);
    } catch (_) {
      return null;
    }
  }
}
