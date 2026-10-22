import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class PhotoStore {
  static Future<Directory> _dir(String folder) async {
    final docs = await getApplicationDocumentsDirectory();
    final dir = Directory('${docs.path}/$folder');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static String _extension(String path) {
    final name = path.replaceAll('\\', '/').split('/').last;
    final dot = name.lastIndexOf('.');
    if (dot <= 0 || dot == name.length - 1) return 'jpg';
    final ext = name.substring(dot + 1).toLowerCase();
    if (ext.length > 4 || !RegExp(r'^[a-z0-9]+$').hasMatch(ext)) {
      return 'jpg';
    }
    return ext;
  }

  /// Copies [sourcePath] into app documents `[folder]/<uuid>.<ext>`.
  /// Deletes [replacePath] after a successful copy when it is a different file.
  static Future<String> copyPickedFile(
    String sourcePath, {
    String? replacePath,
    String folder = 'milestones',
  }) async {
    final dir = await _dir(folder);
    final dest = File('${dir.path}/${_uuid.v4()}.${_extension(sourcePath)}');
    await File(sourcePath).copy(dest.path);
    if (replacePath != null &&
        replacePath.isNotEmpty &&
        replacePath != dest.path) {
      await deleteFile(replacePath);
    }
    return dest.path;
  }

  static Future<void> deleteFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } on FileSystemException {
      // Ignore missing or locked files.
    }
  }
}
