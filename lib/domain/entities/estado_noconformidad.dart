// Fix: códigos 1/2 de API/mock de no conformidad; labels y colores viven en presentation.
enum EstadoNoconformidad {
  noResuelto,
  resuelto;

  int get code => switch (this) {
    EstadoNoconformidad.noResuelto => 1,
    EstadoNoconformidad.resuelto => 2,
  };

  static EstadoNoconformidad fromCode(int code) => switch (code) {
    1 => EstadoNoconformidad.noResuelto,
    2 => EstadoNoconformidad.resuelto,
    _ => throw ArgumentError('Estado no conformidad no válido: $code'),
  };

  static EstadoNoconformidad fromString(String raw) =>
      fromCode(int.parse(raw.trim()));
}
