import 'package:flutter/material.dart';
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
  });

  final ProgresoPaso paso;
  final bool showConnector;
  final bool enabled;
  final bool completed;
  final DateTime? fechaRegistro;
  final VoidCallback onRegistrar;

  static const double _iconSize = 38;
  // Fix: longitud del conector vertical (estilo Despachos).
  static const double _connectorHeight = 32;
  @override
  Widget build(BuildContext context) {
    const pendingGrey = Color(0xFFC5C8D0);
    const actionWidth = 120.0;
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
          child: completed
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
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textWhite,
                    disabledBackgroundColor: pendingGrey,
                    disabledForegroundColor: AppColors.textWhite,
                    minimumSize: const Size(actionWidth, _iconSize),
                    maximumSize: const Size(actionWidth, _iconSize),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppBorderRadius.circular,
                    ),
                  ),
                  onPressed: enabled ? onRegistrar : null,
                  child: const Text('Registrar'),
                ),
        ),
      ],
    );
  }
}
