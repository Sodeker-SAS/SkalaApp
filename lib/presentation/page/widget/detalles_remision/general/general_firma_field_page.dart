import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/firma_digital.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';

class GeneralFirmaFieldPage extends StatelessWidget {
  const GeneralFirmaFieldPage({
    super.key,
    required this.label,
    this.firma,
    this.onFirmar,
    this.signerName,
  });

  final String label;
  final FirmaDigital? firma;
  // Fix: nombre de quien firma (conductor), se muestra bajo la etiqueta.
  final String? signerName;
  // Fix: solo se pasa para el campo que debe mostrar el botón "Firmar" (conductor).
  final Future<void> Function()? onFirmar;

  // Fix: misma altura para TRANSPORTADO POR y RECIBIDO POR, con o sin botón.
  static const double _fieldHeight = 250;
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
    // Fix: fecha_firma_transportador / fecha_firma_recibe_obra vía FirmaDigital.fecha.
    final fechaFirma = firma?.fecha;
    final nombreFirmante = signerName?.trim() ?? '';
    // Fix: botón "Firmar" solo cuando aún no hay firma y el padre lo habilita.
    final mostrarBotonFirmar = imagenFirma == null && onFirmar != null;
    return Center(
      child: Container(
        width: 500,
        height: _fieldHeight,
        padding: _padding,
        decoration: _decoration(),
        child: Column(
          // Fix: sin Expanded, el bloque se centra como grupo en vez de
          // estirar el espacio entre los textos y el botón.
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imagenFirma != null)
              Expanded(
                child: Image.memory(
                  imagenFirma,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              )
            else
              // Fix: el bloque "sin firma" se reduce si no cabe (evita overflow con fontScale alto).
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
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
                          fontSize: AppFontSizes.body * fontScale,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textGrey,
                        ),
                      ),
                      if (mostrarBotonFirmar) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Toca para firmar',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption * fontScale,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            if (mostrarBotonFirmar) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: _borderRadius),
                  ),
                  onPressed: onFirmar,
                  child: Text(
                    'Firmar',
                    style: TextStyle(
                      fontSize: AppFontSizes.body * fontScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: AppFontSizes.body * fontScale,
                color: AppColors.textBlack,
              ),
            ),
            if (nombreFirmante.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                nombreFirmante,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.body * fontScale,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textBlack,
                ),
              ),
            ],
            if (fechaFirma != null) ...[
              const SizedBox(height: 4),
              Text(
                formatearFechaHoraFirma(fechaFirma),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: AppFontSizes.caption * fontScale,
                  color: AppColors.textGrey,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Fix: decodificar base64 solo en presentation; data solo persiste el string.
  static Uint8List? _imagenDesdeFirma(FirmaDigital? firma) {
    final base64Png = firma?.firmaB64;
    if (base64Png == null || base64Png.isEmpty) return null;
    try {
      return base64Decode(base64Png);
    } catch (_) {
      return null;
    }
  }
}
