// Fix: especificación de la remisión (referencia, vidrio, medidas, color);
// la llenará el endpoint del backend, por ahora viene de un mock.
class EspecificacionRemision {
  const EspecificacionRemision({
    required this.reference,
    required this.glass,
    required this.length,
    required this.width,
    required this.aluminumColor,
    required this.quantity,
    required this.installationPercentage,
  });

  final String reference;
  final String glass;
  final String length;
  final String width;
  final String aluminumColor;
  // Fix: cantidad de unidades de la referencia.
  final int quantity;
  // Fix: % de instalación 0–100 (mismo formato que la API de piezas).
  final double installationPercentage;
}
