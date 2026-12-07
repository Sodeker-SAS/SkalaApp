import 'dart:async';

/// Fix: avisa que cambió el estado de una NC (enviada, encolada o rechazada)
/// para que las listas abiertas recarguen. Si el tab de NC cargaba mientras
/// se enviaba, mostraba la misma NC dos veces (pendiente local + backend).
class NoconformidadesChangeSignal {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get changes => _controller.stream;

  void notify() => _controller.add(null);
}
