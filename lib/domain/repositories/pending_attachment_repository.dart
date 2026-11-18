import 'dart:typed_data';

  // Fix: fotos de envíos encolados se guardan como archivo; en la cola solo va
  // su clave (antes base64 en la fila → >2 MB rompía la lectura en Android).
  abstract class PendingAttachmentRepository {
    /// Guarda los bytes con esa clave (nombre de archivo).
    Future<void> save(String fileKey, Uint8List bytes);

    /// Lee el archivo; null si ya no existe. Lanza StorageException si falla la lectura.
    Future<Uint8List?> read(String fileKey);

    /// Borra el archivo; un fallo no se propaga.
    Future<void> delete(String fileKey);
  }