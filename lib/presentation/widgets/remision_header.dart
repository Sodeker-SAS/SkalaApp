import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/connectivity_status_overlay.dart';

// Refactor: constantes de layout del header azul + tarjeta flotante; antes duplicadas en cada page.
const remisionHeaderHeight = 110.0;
const remisionSearchCardOverlap = 15.0;
final remisionBodyBackground = AppColors.remisionBodyBackground;

/// Header azul con imagen de fondo y fila opcional atrás + título/subtítulo.
class RemisionHeader extends StatelessWidget {
  const RemisionHeader({
    super.key,
    required this.height,
    this.backgroundAsset = 'assets/icons/construccion.png',
    this.backgroundImageHeight = 150.0,
    this.onBack,
    this.title,
    this.subtitle,
    this.showLocationIcon = false,
    this.compactTypography = false,
  });

  final double height;
  final String backgroundAsset;
  final double backgroundImageHeight;
  final VoidCallback? onBack;
  final String? title;
  final String? subtitle;
  final bool showLocationIcon;
  final bool compactTypography;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      height: height,
      width: double.infinity,
      color: AppColors.primary,
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: topInset,
            child: Opacity(
              opacity: 0.2,
              child: Image.asset(
                backgroundAsset,
                color: AppColors.textWhite,
                height: backgroundImageHeight,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, topInset + 20, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (onBack != null)
                  Row(
                    children: [
                      Expanded(
                        child: RemisionHeaderBackRow(
                          onBack: onBack!,
                          title: title,
                          subtitle: subtitle,
                          showLocationIcon: showLocationIcon,
                          compactTypography: compactTypography,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Refactor: fila atrás + título extraída de lista_obras, lista_remision y sub_menu_page.
class RemisionHeaderBackRow extends StatelessWidget {
  const RemisionHeaderBackRow({
    super.key,
    required this.onBack,
    this.title,
    this.subtitle,
    this.showLocationIcon = false,
    this.compactTypography = false,
  });

  final VoidCallback onBack;
  final String? title;
  final String? subtitle;
  final bool showLocationIcon;
  final bool compactTypography;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final titleLeftPadding = compactTypography ? 10.0 : 5.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onBack,
            child: Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
              child: Icon(
                Icons.arrow_back_rounded,
                color: AppColors.textWhite,
                size: 30,
              ),
            ),
          ),
        ),
        if (title != null)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: titleLeftPadding),
              // Fix: 1 línea + ellipsis (“esto es un ejempl…”) para caber en altura 110 sin overflow.
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Fix: el título termina antes de la píldora wifi+campana
                  // (overlay global) en vez de quedar debajo de ella.
                  Padding(
                    padding: const EdgeInsets.only(
                      right: statusOverlayReservedWidth - 16,
                    ),
                    child: Text(
                      title!,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: (compactTypography ? 18 : 20) * fontScale,
                        fontWeight: compactTypography
                            ? FontWeight.w700
                            : FontWeight.w800,
                        color: AppColors.textWhite,
                        height: compactTypography ? null : 1.15,
                      ),
                    ),
                  ),

                  if (subtitle != null) ...[
                    if (showLocationIcon)
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            color: AppColors.textWhite,
                            size: 18 * fontScale,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              subtitle!,
                              maxLines: 1,
                              softWrap: false,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 18 * fontScale,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textWhite,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      Text(
                        subtitle!,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18 * fontScale,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textWhite,
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
