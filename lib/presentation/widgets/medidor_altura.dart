import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Avisa la altura de su hijo cada vez que cambia.
///
/// Sirve para que una lista empiece justo debajo de una tarjeta flotante cuya
/// altura depende del contenido (filtros, escala de fuente, orientación), en
/// vez de un padding fijo que se queda corto.
class MedidorAltura extends SingleChildRenderObjectWidget {
  const MedidorAltura({
    super.key,
    required this.onAltura,
    required Widget super.child,
  });

  final ValueChanged<double> onAltura;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMedidorAltura(onAltura);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) {
    (renderObject as _RenderMedidorAltura).onAltura = onAltura;
  }
}

class _RenderMedidorAltura extends RenderProxyBox {
  _RenderMedidorAltura(this.onAltura);

  ValueChanged<double> onAltura;
  double? _ultima;

  @override
  void performLayout() {
    super.performLayout();
    final altura = size.height;
    if (altura == _ultima) return;
    _ultima = altura;
    // No se puede reconstruir durante el layout: se avisa al terminar el frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => onAltura(altura));
  }
}
