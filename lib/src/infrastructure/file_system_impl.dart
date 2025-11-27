import 'dart:io';

import '../domain/repositories/i_file_system.dart';

/// Concrete implementation of file system operations
class FileSystemImpl implements IFileSystem {
  @override
  Future<void> createDirectory(String path) async {
    final dir = Directory(path);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
  }

  @override
  Future<bool> directoryExists(String path) async {
    return Directory(path).exists();
  }

  @override
  Future<void> writeFile(String path, String content) async {
    final file = File(path);
    await file.writeAsString(content);
  }

  @override
  Future<bool> fileExists(String path) async {
    return File(path).exists();
  }

  @override
  Future<String> readFile(String path) async {
    final file = File(path);
    return file.readAsString();
  }

  @override
  Future<List<String>> getDirectoryStructure(String path) async {
    final dir = Directory(path);
    if (!await dir.exists()) {
      return [];
    }

    final entities = await dir.list(recursive: true).toList();
    final directories = entities.whereType<Directory>();

    final relativePaths = <String>[];
    for (final directory in directories) {
      // Get path relative to the root path
      var relativePath = directory.path.substring(path.length);

      // Remove leading separator if present
      if (relativePath.startsWith(Platform.pathSeparator)) {
        relativePath = relativePath.substring(1);
      }

      // Normalize separators to forward slash
      relativePath = relativePath.replaceAll(Platform.pathSeparator, '/');

      // Skip empty paths and hidden folders
      if (relativePath.isNotEmpty &&
          !relativePath.split('/').any((p) => p.startsWith('.'))) {
        relativePaths.add(relativePath);
      }
    }

    // Sort for consistent output
    relativePaths.sort();
    return relativePaths;
  }
}
