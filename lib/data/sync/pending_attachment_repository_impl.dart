import 'dart:io';
  import 'dart:typed_data';

  import 'package:path/path.dart' as p;
  import 'package:sqflite/sqflite.dart';
  import 'package:skala/core/error/app_exception.dart';
  import 'package:skala/core/logging/app_logger.dart';
  import 'package:skala/domain/repositories/pending_attachment_repository.dart';

  // Fix: archivos en una carpeta junto a la BD (persistente; el SO no la vacía
  // como la caché). Se guarda solo el nombre: en iOS la ruta absoluta del
  // contenedor cambia entre actualizaciones, así que se resuelve al leer.
  class PendingAttachmentRepositoryImpl implements PendingAttachmentRepository {
    PendingAttachmentRepositoryImpl({AppLogger? logger})
      : _logger = logger ?? AppLogger.instance;

    static const _folderName = 'pending_attachments';
    static const _tag = 'PendingSync';
    final AppLogger _logger;

    Future<File> _file(String fileKey) async {
      final folder = Directory(p.join(await getDatabasesPath(), _folderName));
      if (!await folder.exists()) await folder.create(recursive: true);
      return File(p.join(folder.path, fileKey));
    }

    @override
    Future<void> save(String fileKey, Uint8List bytes) async {
      try {
        final file = await _file(fileKey);
        await file.writeAsBytes(bytes, flush: true);
      } catch (e, st) {
        _logger.error(
          'No se pudo guardar foto pendiente $fileKey',
          error: e,
          stackTrace: st,
          tag: _tag,
        );
        throw StorageException('No se pudo guardar la foto pendiente', cause: e);
      }
    }

    @override
    Future<Uint8List?> read(String fileKey) async {
      try {
        final file = await _file(fileKey);
        if (!await file.exists()) return null;
        return await file.readAsBytes();
      } catch (e, st) {
        _logger.error(
          'No se pudo leer foto pendiente $fileKey',
          error: e,
          stackTrace: st,
          tag: _tag,
        );
        throw StorageException('No se pudo leer la foto pendiente', cause: e);
      }
    }

    @override
    Future<void> delete(String fileKey) async {
      try {
        final file = await _file(fileKey);
        if (await file.exists()) await file.delete();
      } catch (e) {
        // Fix: no borrar un archivo ya enviado solo deja basura; no es un error de envío.
        _logger.warning('No se pudo borrar foto pendiente $fileKey: $e', tag: _tag);
      }
    }
  }