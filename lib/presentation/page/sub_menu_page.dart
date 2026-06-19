import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';

class SubMenuPage extends StatefulWidget {
  const SubMenuPage({super.key});
  @override
  State<SubMenuPage> createState() => _SubMenuPageState();
}

class _SubMenuPageState extends State<SubMenuPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        foregroundColor: AppColors.primary,
        backgroundColor: Colors.transparent,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        title: Text('Nombre de la obra'),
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
                    padding: const EdgeInsets.only(left: 16, right: 16),
                    child: _SubMenuGreeting(fontScale: context.fontScale),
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
                              ontap: () {},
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
                            // Fix: el PNG trae más padding vertical; escala para igualar peso visual con recibido.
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
    required this.titulo,
    required this.imagen,
    required this.ontap,
    required this.color,
    this.iconScale = 1,
  });

  final String titulo;
  final String imagen;
  final VoidCallback ontap;
  final Color color;
  final double iconScale;
  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,

      borderRadius: BorderRadius.circular(5),
      child: SizedBox(
        height: 180,
        child: InkWell(
          onTap: ontap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                height: double.infinity,
                width: 15,

                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5),
                    bottomLeft: Radius.circular(5),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(left: 25),
                child: Container(
                  width: 115,
                  height: 115,
                  clipBehavior: Clip.antiAlias,
                  // Fix: fondo suave + PNG teñido con `color`; `iconScale` compensa padding distinto entre assets.
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(100),
                  ),

                  child: Padding(
                    padding: const EdgeInsets.all(30),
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
              SizedBox(width: 20),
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
                  SizedBox(height: 20),
                  Container(
                    width: 20,
                    height: 2,
                    decoration: BoxDecoration(color: color),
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

class _SubMenuGreeting extends StatelessWidget {
  const _SubMenuGreeting({required this.fontScale});
  final double fontScale;

  @override
  Widget build(BuildContext context) {
    return Row(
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
      ],
    );
  }
}
