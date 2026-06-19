import 'package:flutter/material.dart';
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
        foregroundColor: AppColors.text3,
        backgroundColor: AppColors.primary,
        title: Text('Nombre de la obra'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          _SubMenuBackgroundDecor(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: _SubmenuRecibe(
                    titulo: 'Recibe',
                    imagen: 'assets/icons/icon_recibido.png',
                    ontap: () {},
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: _SubmenuRecibe(
                    titulo: 'Instalar',
                    imagen: 'assets/icons/icon_instalar.png',
                    ontap: () {},
                  ),
                ),
              ],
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
      children: [
        Positioned(
          top: -60,
          left: -50,
          child: _DecorBlob(size: 180, color: Color(0xFFE8EEF8)),
        ),
        Positioned(top: 24, right: 16, child: _DotGrid()),
      ],
    );
  }
}

class _DecorBlob extends StatelessWidget {
  const _DecorBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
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
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color.fromARGB(255, 12, 105, 255),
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
  });

  final String titulo;
  final String imagen;
  final VoidCallback ontap;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 8,
      color: AppColors.primary,
      shadowColor: AppColors.primary,
      borderRadius: BorderRadius.circular(5),
      child: InkWell(
        onTap: ontap,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 80, bottom: 20),
              child: SizedBox(
                width: 100,
                height: 100,
                child: Image.asset(imagen),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 60),
              child: Text(
                titulo,
                style: TextStyle(
                  color: AppColors.text3,
                  fontSize: 20 * context.fontScale,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
