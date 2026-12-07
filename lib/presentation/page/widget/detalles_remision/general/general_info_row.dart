import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

class InfoRow extends StatelessWidget {
  const InfoRow({
    super.key,
    required this.icon,
    required this.text,
    required this.value,
    required this.color,
    this.valueColor,
  });
  final IconData icon;
  final String text;
  final String value;
  final Color color;
  // Fix: color solo del texto del valor (p. ej. estado); null = negro.
  final Color? valueColor;
  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final valueText = value.isEmpty ? '' : value;
    final textColor = valueColor ?? AppColors.textBlack;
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
                  fontSize: AppFontSizes.caption * fontScale,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              _valueChip(valueText, textColor, fontScale),
            ],
          ),
        ),
      ],
    );
  }

  // Fix: con valueColor el valor va en una píldora como la del diseño de
  // referencia: fondo del color en baja opacidad, borde fino del mismo color
  // y texto centrado en tipo oración ("En transito"), no en mayúsculas.
  Widget _valueChip(String valueText, Color textColor, double fontScale) {
    final chipColor = valueColor;
    if (chipColor == null) {
      return Text(
        valueText,
        style: TextStyle(
          fontSize: AppFontSizes.caption * fontScale,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      );
    }
    return Container(
      constraints: const BoxConstraints(minWidth: 120),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      decoration: BoxDecoration(
        color: chipColor.withValues(alpha: 0.12),
        border: Border.all(color: chipColor.withValues(alpha: 0.35)),
        borderRadius: AppBorderRadius.circular,
      ),
      child: Text(
        _sentenceCase(valueText),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: AppFontSizes.caption * fontScale,
          fontWeight: FontWeight.w600,
          color: chipColor,
        ),
      ),
    );
  }

  static String _sentenceCase(String value) {
    final lower = value.trim().toLowerCase();
    if (lower.isEmpty) return lower;
    return lower[0].toUpperCase() + lower.substring(1);
  }
}
