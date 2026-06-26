import 'package:signature/signature.dart';

class FirmaController {
  final SignatureController signatureController = SignatureController();

  // Fix: liberar el canvas de firma al salir de la pantalla (mismo ciclo que LoginScope).
  void dispose() {
    signatureController.dispose();
  }
}
