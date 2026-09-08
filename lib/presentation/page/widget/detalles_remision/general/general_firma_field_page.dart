import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

class GeneralFirmaFieldPage extends StatelessWidget {
  const GeneralFirmaFieldPage({super.key, required this.label, this.firma});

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
