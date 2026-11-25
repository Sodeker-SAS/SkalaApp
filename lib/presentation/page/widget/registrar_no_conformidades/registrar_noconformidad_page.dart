import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/presentation/page/widget/registrar_no_conformidades/registrar_accion_media_card.dart';
import 'package:skala/presentation/page/widget/registrar_no_conformidades/registrar_btn_guardar_page.dart';
import 'package:skala/presentation/page/widget/registrar_no_conformidades/registrar_imagenes_strip.dart';
import 'package:skala/presentation/page/widget/registrar_no_conformidades/registrar_info_articuloscard.dart';
import 'package:skala/presentation/page/widget/registrar_no_conformidades/registrar_seccion_titulo.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/noconformidad_media_picker.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

class RegistrarNoconformidadPage extends StatefulWidget {
  const RegistrarNoconformidadPage({super.key, required this.borrador});

  final Noconformidad borrador;

  @override
  State<RegistrarNoconformidadPage> createState() =>
      _RegistrarNoconformidadPageState();
}

class _RegistrarNoconformidadPageState
    extends State<RegistrarNoconformidadPage> {
  static const _maxObservacion = 500;

  late final TextEditingController _observacionController;
  final List<String> _imagenPaths = [];

  // Fix: tintes del mock — azul suave para iconos/badge sin inventar tema global.
  static final _iconBg = AppColors.secondary.withValues(alpha: 0.12);
  static final _cardBorder = Colors.grey.shade200;
  static final _cardRadius = AppBorderRadius.circular;

  @override
  void initState() {
    super.initState();
    _observacionController = TextEditingController(
      text: widget.borrador.observacion,
    );
    _observacionController.addListener(() => setState(() {}));
    _imagenPaths.addAll(widget.borrador.imagenPaths);
  }

  @override
  void dispose() {
    _observacionController.dispose();
    super.dispose();
  }

  Future<void> _abrirGaleria() async {
    final rutas = await pickNoconformidadImagenesDesdeGaleria();
    if (rutas.isEmpty || !mounted) return;
    setState(() => _imagenPaths.addAll(rutas));
  }

  Future<void> _abrirCamara() async {
    final ruta = await pickNoconformidadFotoCamara(context);
    if (ruta == null || !mounted) return;
    setState(() => _imagenPaths.add(ruta));
  }

  int _contarArticulos(String articulos) {
    if (articulos.trim().isEmpty) return 0;
    return articulos
        .split('-')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    final item = widget.borrador;
    final obsLen = _observacionController.text.characters.length;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            RemisionHeader(
              height: headerTotal,
              onBack: () => context.pop(),
              title: 'Registrar no conformidad',
              subtitle: 'OP ${item.displayOp}',
              compactTypography: true,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  InfoArticuloCard(
                    item: item,
                    iconBg: _iconBg,
                    cardBorder: _cardBorder,
                    cardRadius: _cardRadius,
                    cantArticulos: _contarArticulos(item.articulos),
                  ),
                  const SizedBox(height: 20),
                  SeccionTitulo(
                    icon: Icons.chat_bubble_outline,
                    titulo: 'Observación',
                    iconBg: _iconBg,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _observacionController,
                    minLines: 5,
                    maxLines: null,
                    maxLength: _maxObservacion,
                    buildCounter:
                        (
                          context, {
                          required currentLength,
                          required isFocused,
                          required maxLength,
                        }) => Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            '$obsLen/$_maxObservacion',
                            style: TextStyle(
                              color: AppColors.textGrey,
                              fontSize: 12 * context.fontScale,
                            ),
                          ),
                        ),
                    decoration: InputDecoration(
                      hintText: 'Describe la no conformidad...',
                      hintStyle: TextStyle(color: AppColors.textGrey),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.all(14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: _cardRadius,
                        borderSide: BorderSide(color: _cardBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: _cardRadius,
                        borderSide: BorderSide(
                          color: AppColors.secondary,
                          width: 1.4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SeccionTitulo(
                    icon: Icons.photo_camera_outlined,
                    titulo: 'Evidencia fotográfica',
                    iconBg: _iconBg,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Agrega fotos que soporten la no conformidad',
                    style: TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 13 * context.fontScale,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AccionMediaCard(
                          icon: Icons.photo_camera_outlined,
                          titulo: 'Tomar foto',
                          subtitulo: 'Usar cámara',
                          iconBg: _iconBg,
                          cardBorder: _cardBorder,
                          cardRadius: _cardRadius,
                          onTap: _abrirCamara,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AccionMediaCard(
                          icon: Icons.image_outlined,
                          titulo: 'Seleccionar',
                          subtitulo: 'Desde galería',
                          iconBg: _iconBg,
                          cardBorder: _cardBorder,
                          cardRadius: _cardRadius,
                          onTap: _abrirGaleria,
                        ),
                      ),
                    ],
                  ),
                  if (_imagenPaths.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    RegistrarImagenesStrip(
                      imagenPaths: _imagenPaths,
                      cardRadius: _cardRadius,
                      onRemove: (index) =>
                          setState(() => _imagenPaths.removeAt(index)),
                    ),
                  ],
                  const SizedBox(height: 28),
                  RegistrarBtnGuardarPage(
                    borrador: item,
                    observacionController: _observacionController,
                    imagenPaths: _imagenPaths,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
