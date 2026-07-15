import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

class SubMenuPage extends StatefulWidget {
  const SubMenuPage({super.key, required this.obra});
  final Obra obra;
  @override
  State<SubMenuPage> createState() => _SubMenuPageState();
}

class _SubMenuPageState extends State<SubMenuPage> {
  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        // Fix: Column en lugar de Stack; el scroll a pantalla completa tapaba el InkWell del atrás en landscape.
        body: Column(
          children: [
            RemisionHeader(
              height: headerTotal,
              backgroundAsset: 'assets/icons/oficina.png',
              backgroundImageHeight: 160,
              onBack: () => context.pop(),
              title: widget.obra.obra,
              subtitle: widget.obra.direccion,
              compactTypography: true,
            ),
            // Fix: LayoutBuilder + minHeight centra las tarjetas en vertical; el scroll sigue si no caben.
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 10,
                      bottom: 10,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: _SubmenuRecibe(
                              color: AppColors.primary,
                              titulo: 'Recibe',
                              imagen: 'assets/icons/icon_recibido.png',
                              descripcion:
                                  'Registra y confirma los materiales que llegan a la obra.',
                              ontap: () {
                                context.push(
                                  '/listado_remision',
                                  extra: widget.obra,
                                );
                              },
                            ),
                          ),
                          //const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: _SubmenuRecibe(
                              color: AppColors.secondary,
                              titulo: 'Instalar',
                              imagen: 'assets/icons/icon_instalar.png',
                              descripcion:
                                  'Registra e informa la instalación de materiales en la obra.',
                              iconScale: 370 / 305,
                              ontap: () {
                                context.push(
                                  '/listado_estructura',
                                  extra: widget.obra,
                                );
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: _SubmenuRecibe(
                              descripcion: 'Seguimiento de la obra',
                              titulo: 'Seguimientos',
                              imagen: 'assets/icons/seguimiento.png',
                              iconScale: 250 / 305,
                              ontap: () {
                                context.push('/seguimiento');
                              },
                              color: AppColors.primary,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: _SubmenuRecibe(
                              descripcion:
                                  'Registra e informa no conformidades del listado de las estructuras',
                              titulo: 'Registro no conformidades',
                              imagen: 'assets/icons/no_conformidad.png',
                              iconScale: 290 / 305,
                              ontap: () {
                                // Fix: pasar obra al Scope de no-conformidades (título/contexto).
                                context.push(
                                  '/noconformidades',
                                  extra: widget.obra,
                                );
                              },
                              color: AppColors.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmenuRecibe extends StatelessWidget {
  const _SubmenuRecibe({
    required this.descripcion,
    required this.titulo,
    required this.imagen,
    required this.ontap,
    required this.color,
    this.iconScale = 1,
  });

  final String titulo;
  final String descripcion;
  final String imagen;
  final VoidCallback ontap;
  final Color color;
  final double iconScale;
  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      borderRadius: AppBorderRadius.circular,
      // Fix: sin clip la franja lateral no respetaba las esquinas redondeadas de la tarjeta.
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 180,
        child: InkWell(
          onTap: ontap,
          child: Stack(
            children: [
              // Fix: en Row sin stretch el Container sin hijo colapsaba a altura 0; Positioned llena la tarjeta.
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 10,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.only(
                      topLeft: AppBorderRadius.radius,
                      bottomLeft: AppBorderRadius.radius,
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 15),
                  Padding(
                    padding: const EdgeInsets.only(left: 10, right: 20),
                    child: Container(
                      width: 100,
                      height: 100,
                      clipBehavior: Clip.antiAlias,
                      // Fix: fondo suave + PNG teñido con `color`; `iconScale` compensa padding distinto entre assets.
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Transform.scale(
                          scale: iconScale,
                          child: Image.asset(
                            imagen,
                            color: color,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          titulo,
                          style: TextStyle(
                            color: AppColors.text1,
                            fontSize: 20 * context.fontScale,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 15),
                        Container(
                          width: 20,
                          height: 2,
                          decoration: BoxDecoration(color: color),
                        ),
                        SizedBox(height: 15),
                        Text(descripcion),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 15, left: 15),
                    child: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
