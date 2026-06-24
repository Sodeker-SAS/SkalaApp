import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

class SubMenuPage extends StatefulWidget {
  const SubMenuPage({super.key, required this.obra});
  final Obra obra;
  @override
  State<SubMenuPage> createState() => _SubMenuPageState();
}

class _SubMenuPageState extends State<SubMenuPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        foregroundColor: AppColors.text3,
        backgroundColor: AppColors.primary,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.light,
        ),
        title: Text('Menu Obra'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          _SubMenuBackgroundDecor(),
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 10,
                    ),
                    child: _SubMenuGreeting(
                      fontScale: context.fontScale,
                      nombreObra: widget.obra.obra,
                      direccionObra: widget.obra.direccion,
                    ),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 10,
                      bottom: 10,
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(5),
                          child: SizedBox(
                            child: _SubmenuRecibe(
                              color: AppColors.primary,
                              titulo: 'Recibe',
                              imagen: 'assets/icons/icon_recibido.png',
                              descripcion:
                                  'Registra y confirma los \nmateriales que llegan \na la obra.',
                              ontap: () {
                                context.push(
                                  '/listado_remision',
                                  extra: widget.obra,
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.all(5),
                          child: _SubmenuRecibe(
                            color: AppColors.secondary,
                            titulo: 'Instalar',
                            imagen: 'assets/icons/icon_instalar.png',
                            descripcion:
                                'Registra e informa la \ninstalación de materiales \nen la obra.',
                            iconScale: 370 / 305,
                            ontap: () {},
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SubMenuBackgroundDecor extends StatelessWidget {
  const _SubMenuBackgroundDecor();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: [Positioned(top: 24, right: 16, child: _DotGrid())],
    );
  }
}

class _DotGrid extends StatelessWidget {
  const _DotGrid();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 56,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: 24,
        itemBuilder: (_, _) => Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFD8DEE8),
          ),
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
      child: SizedBox(
        height: 180,
        child: InkWell(
          onTap: ontap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: double.infinity,
                width: 15,

                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: AppBorderRadius.radius,
                    bottomLeft: AppBorderRadius.radius,
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 0),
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

              Column(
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
              Padding(
                padding: const EdgeInsets.only(right: 15),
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
        ),
      ),
    );
  }
}

class _SubMenuGreeting extends StatelessWidget {
  const _SubMenuGreeting({
    required this.fontScale,
    required this.nombreObra,
    required this.direccionObra,
  });
  final double fontScale;
  final String nombreObra;
  final String direccionObra;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Icon(
                  Icons.apartment_rounded,
                  color: AppColors.primary,
                  size: 45,
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(top: 15, bottom: 50),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombreObra,
                      style: TextStyle(
                        color: AppColors.text1,
                        fontSize: 18 * fontScale,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      direccionObra,
                      style: TextStyle(
                        color: AppColors.text1,
                        fontSize: 14 * fontScale,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
