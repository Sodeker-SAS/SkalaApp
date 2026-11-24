import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: mismo lenguaje visual que detalle_remision_general_page.dart (_InfoCard/_InfoRow),
// recreado aquí porque esos widgets son privados de esa pantalla.
class RecepcionInfoRow extends StatelessWidget {
  const RecepcionInfoRow({
    super.key,
    required this.icon,
    required this.text,
    required this.value,
  });

  final IconData icon;
  final String text;
  final String value;

  @override
  Widget build(BuildContext context) {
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
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textBlack,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class RecepcionInfoCard extends StatelessWidget {
  const RecepcionInfoCard({
    super.key,
    required this.icon,
    required this.title,
    this.rows = const [],
    this.children = const [],
  });

  final IconData icon;
  final String title;
  final List<RecepcionInfoRow> rows;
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
    return Padding(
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
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.2),
                borderRadius: const BorderRadius.only(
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
                    child: Icon(icon, size: 18, color: AppColors.secondary),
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
    );
  }
}

class CantidadRecibidoRow extends StatelessWidget {
  const CantidadRecibidoRow({
    super.key,
    required this.cantidad,
    required this.recibidoController,
    required this.cantidadColor,
  });

  final int cantidad;
  final TextEditingController recibidoController;
  // Fix: azul (vacío), verde (coincide), rojo (no coincide), igual que el detalle.
  final Color cantidadColor;

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.bold,
      color: AppColors.textGrey,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'CANTIDAD',
                textAlign: TextAlign.center,
                style: labelStyle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'RECIBIDO',
                textAlign: TextAlign.center,
                style: labelStyle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: cantidadColor,
                    foregroundColor: AppColors.textWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppBorderRadius.circular,
                    ),
                  ),
                  onPressed: () =>
                      recibidoController.text = cantidad.toString(),
                  child: Text(cantidad.toString()),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: 44,
                child: TextField(
                  controller: recibidoController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
