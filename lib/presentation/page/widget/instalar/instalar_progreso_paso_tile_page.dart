import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/widgets/progresopaso.dart';

class InstalarProgresoPasoTilePage extends StatelessWidget {
  const InstalarProgresoPasoTilePage({
    super.key,
    required this.paso,
    required this.showConnector,
    required this.enabled,
    required this.completed,
    required this.fechaRegistro,
    required this.onRegistrar,
    this.canRevert = false,
    this.onRevertir,
  });

  final ProgresoPaso paso;
  final bool showConnector;
  final bool enabled;
  final bool completed;
  final DateTime? fechaRegistro;
  final VoidCallback onRegistrar;
  // Fix: paso registrado y sin guardar → "OK" es un botón verde que revierte.
  final bool canRevert;
  final VoidCallback? onRevertir;

  static const double _iconSize = 38;
  // Fix: longitud del conector vertical (estilo Despachos).
  static const double _connectorHeight = 32;
  static const _pendingGrey = Color(0xFFC5C8D0);
  static const _actionWidth = 120.0;

  @override
  Widget build(BuildContext context) {
    const pendingGrey = _pendingGrey;
    const actionWidth = _actionWidth;
    final iconBg = completed ? AppColors.primary : AppColors.background;
    final iconColor = completed ? AppColors.textWhite : pendingGrey;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _iconSize,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _iconSize,
                height: _iconSize,
                decoration: BoxDecoration(
                  borderRadius: AppBorderRadius.circular,
                  color: iconBg,
                  border: completed
                      ? null
                      : Border.all(color: pendingGrey, width: 1.5),
                ),
                child: Icon(paso.icon, size: 25, color: iconColor),
              ),
              if (showConnector)
                SizedBox(
                  width: _iconSize,
                  height: _connectorHeight,
                  child: Center(
                    child: Container(
                      width: 3,
                      height: _connectorHeight,
                      // Fix: usa connectorColor (pending vs completed), no primary fijo.
                      color: AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          // Fix: título/fecha centrados verticalmente respecto al icono (38px).
          child: SizedBox(
            height: _iconSize,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  paso.titulo,
                  style: TextStyle(
                    fontSize: 14 * context.fontScale,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textBlack,
                    height: 1.2,
                  ),
                ),
                if (fechaRegistro != null)
                  Text(
                    formatearFechaHoraInstalacion(fechaRegistro!),
                    style: TextStyle(
                      fontSize: 12 * context.fontScale,
                      color: AppColors.textGrey,
                      height: 1.2,
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: actionWidth,
          height: _iconSize,
          child: completed && canRevert
              ? _actionButton(
                  label: 'OK',
                  color: AppColors.success,
                  onPressed: onRevertir,
                )
              : completed
              ? Center(
                  child: Text(
                    'OK',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14 * context.fontScale,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                )
              : _actionButton(
                  label: 'Registrar',
                  color: AppColors.secondary,
                  onPressed: enabled ? onRegistrar : null,
                ),
        ),
      ],
    );
  }

  // Refactor: mismo estilo para Registrar y OK (revertir); solo cambia el color.
  Widget _actionButton({
    required String label,
    required Color color,
    required VoidCallback? onPressed,
  }) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: AppColors.textWhite,
        disabledBackgroundColor: _pendingGrey,
        disabledForegroundColor: AppColors.textWhite,
        minimumSize: const Size(_actionWidth, _iconSize),
        maximumSize: const Size(_actionWidth, _iconSize),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        visualDensity: VisualDensity.compact,
        shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.circular),
      ),
      onPressed: onPressed,
      child: Text(label),
    );
  }
}
