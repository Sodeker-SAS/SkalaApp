import 'package:material_ui/material_ui.dart';

class CamaraShutterButton extends StatelessWidget {
  const CamaraShutterButton({
    super.key,
    required this.onTap,
    required this.cargando,
  });
  final VoidCallback? onTap;
  final bool cargando;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 78,
        height: 78,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
          color: Colors.transparent,
        ),
        padding: const EdgeInsets.all(4),
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: cargando ? Colors.white54 : Colors.white,
          ),
          child: cargando
              ? const Padding(
                  padding: EdgeInsets.all(18),
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.black54,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}
