import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

class DetalleRemisionGeneralPage extends StatefulWidget {
  const DetalleRemisionGeneralPage({super.key});
  @override
  State<DetalleRemisionGeneralPage> createState() =>
      _DetalleRemisionGeneralPageState();
}

class _DetalleRemisionGeneralPageState
    extends State<DetalleRemisionGeneralPage> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _InfoRow(
          icon: Icons.person,
          text: 'Nombre',
          value: 'Juan Perez',
          color: AppColors.secondary,
        ),
      ],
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
    final textColor = color ?? Colors.black;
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
