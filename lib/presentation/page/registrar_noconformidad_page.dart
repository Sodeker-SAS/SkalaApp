import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/noconformidad_media_picker.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: UI alineada al mock de registro NC; lógica (obs/fotos/guardar) sin cambios de capas.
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

  // Fix: sin observación → alerta; con datos → confirmar antes de guardar.
  Future<void> _onGuardarPressed() async {
    final observacion = _observacionController.text.trim();

    if (observacion.isEmpty) {
      await AppAlertDialog.showMensaje(
        context: context,
        titulo: 'Observación requerida',
        mensaje:
            'Debes escribir una observación para registrar la no conformidad.',
        botonColor: AppColors.secondary,
      );
      return;
    }

    final confirmado = await AppAlertDialog.showConfirmacion(
      context: context,
      titulo: '¿Confirmar guardado?',
      mensaje:
          'Se registrará la no conformidad con la observación y evidencias ingresadas.',
      cancelarTexto: 'Cancelar',
      confirmarTexto: 'Guardar',
      confirmarColor: AppColors.secondary,
      iconAsset: 'assets/icons/confirma.svg',
    );
    if (!mounted || confirmado != true) return;

    final guardada = widget.borrador.copyWith(
      observacion: observacion,
      imagenPaths: List<String>.from(_imagenPaths),
    );
    context.pop(guardada);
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
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            RemisionHeader(
              height: headerTotal,
              onBack: () => context.pop(),
              title: 'Registrar no conformidad',
              subtitle: 'OP ${item.op}',
              compactTypography: true,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                children: [
                  _InfoArticuloCard(
                    item: item,
                    iconBg: _iconBg,
                    cardBorder: _cardBorder,
                    cardRadius: _cardRadius,
                    cantArticulos: _contarArticulos(item.articulos),
                  ),
                  const SizedBox(height: 20),
                  _SeccionTitulo(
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
                              color: AppColors.text2,
                              fontSize: 12 * context.fontScale,
                            ),
                          ),
                        ),
                    decoration: InputDecoration(
                      hintText: 'Describe la no conformidad...',
                      hintStyle: TextStyle(color: AppColors.text2),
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
                  _SeccionTitulo(
                    icon: Icons.photo_camera_outlined,
                    titulo: 'Evidencia fotográfica',
                    iconBg: _iconBg,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Agrega fotos que soporten la no conformidad',
                    style: TextStyle(
                      color: AppColors.text2,
                      fontSize: 13 * context.fontScale,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _AccionMediaCard(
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
                        child: _AccionMediaCard(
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
                    SizedBox(
                      height: 88,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _imagenPaths.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final path = _imagenPaths[index];
                          return Stack(
                            children: [
                              // Fix: tap en miniatura → zoom a pantalla completa.
                              GestureDetector(
                                onTap: () => openNoconformidadImagenViewer(
                                  context,
                                  rutas: List<String>.from(_imagenPaths),
                                  indiceInicial: index,
                                ),
                                child: ClipRRect(
                                  borderRadius: _cardRadius,
                                  child: Image.file(
                                    File(path),
                                    width: 88,
                                    height: 88,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      width: 88,
                                      height: 88,
                                      color: AppColors.remisionBodyBackground,
                                      child: Icon(
                                        Icons.broken_image_outlined,
                                        color: AppColors.text2,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: InkWell(
                                  onTap: () => setState(
                                    () => _imagenPaths.removeAt(index),
                                  ),
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.black54,
                                    child: Icon(
                                      Icons.close,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.secondary,
                          shape: RoundedRectangleBorder(
                            borderRadius: _cardRadius,
                          ),
                        ),
                        onPressed: _onGuardarPressed,
                        icon: Icon(
                          Icons.save_outlined,
                          color: AppColors.text3,
                          size: 22,
                        ),
                        label: Text(
                          'Guardar',
                          style: TextStyle(
                            fontSize: 16 * context.fontScale,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text3,
                          ),
                        ),
                      ),
                    ),
                  ),
                  //const SizedBox(height: 25),
                  /*Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 16,
                        color: AppColors.text2,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'La información se guardará para su revisión',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.text2,
                            fontSize: 12 * context.fontScale,
                          ),
                        ),
                      ),
                    ],
                  ),*/
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeccionTitulo extends StatelessWidget {
  const _SeccionTitulo({
    required this.icon,
    required this.titulo,
    required this.iconBg,
  });

  final IconData icon;
  final String titulo;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: AppColors.secondary),
        ),
        const SizedBox(width: 8),
        Text(
          titulo,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15 * context.fontScale,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _AccionMediaCard extends StatelessWidget {
  const _AccionMediaCard({
    required this.icon,
    required this.titulo,
    required this.subtitulo,
    required this.iconBg,
    required this.cardBorder,
    required this.cardRadius,
    required this.onTap,
  });

  final IconData icon;
  final String titulo;
  final String subtitulo;
  final Color iconBg;
  final Color cardBorder;
  final BorderRadius cardRadius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      borderRadius: cardRadius,
      child: InkWell(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          onTap();
        },
        borderRadius: cardRadius,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: cardRadius,
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.secondary, size: 22),
              ),
              const SizedBox(height: 10),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14 * context.fontScale,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitulo,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12 * context.fontScale,
                  color: AppColors.text2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoArticuloCard extends StatelessWidget {
  const _InfoArticuloCard({
    required this.item,
    required this.iconBg,
    required this.cardBorder,
    required this.cardRadius,
    required this.cantArticulos,
  });

  final Noconformidad item;
  final Color iconBg;
  final Color cardBorder;
  final BorderRadius cardRadius;
  final int cantArticulos;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: cardRadius,
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.assignment_outlined,
                  color: AppColors.secondary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.descripcion.toUpperCase(),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14 * context.fontScale,
                        color: AppColors.primary,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: iconBg,
                            borderRadius: AppBorderRadius.circular,
                          ),
                          child: Text(
                            'OP ${item.op}',
                            style: TextStyle(
                              color: AppColors.secondary,
                              fontWeight: FontWeight.w700,
                              fontSize: 11 * context.fontScale,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (item.articulos.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 16,
                  color: AppColors.secondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Artículos ($cantArticulos)',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13 * context.fontScale,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              item.articulos.toUpperCase(),
              style: TextStyle(
                color: AppColors.text2,
                fontSize: 12 * context.fontScale,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
