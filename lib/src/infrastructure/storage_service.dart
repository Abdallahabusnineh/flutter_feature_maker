import 'dart:io';

import 'package:path/path.dart' as p;

import '../domain/entities/storage_scope.dart';

/// Service for managing storage paths
class StorageService {
  static const String _globalDirName = '.feature_maker';

  /// Overrides for the global/local base directories. When null, the global
  /// path resolves under the user's home directory and the local path resolves
  /// to the current working directory. Tests inject temp directories here.
  final String? globalPathOverride;
  final String? localPathOverride;

  StorageService({this.globalPathOverride, this.localPathOverride});

  /// Get the file path for a given scope
  Future<File> getFile(String filename, StorageScope scope) async {
    final dir = await getDirectory(scope);
    return File(p.join(dir.path, filename));
  }

  /// Get the directory for a given scope
  Future<Directory> getDirectory(StorageScope scope) async {
    String path;
    if (scope == StorageScope.global) {
      path = globalPathOverride ?? await _getGlobalPath();
    } else {
      path = localPathOverride ?? Directory.current.path;
    }

    final dir = Directory(path);
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// Get the global storage path (User Home)
  Future<String> _getGlobalPath() async {
    final envVars = Platform.environment;
    String? home;

    if (Platform.isMacOS) {
      home = envVars['HOME'];
    } else if (Platform.isLinux) {
      home = envVars['HOME'];
    } else if (Platform.isWindows) {
      home = envVars['UserProfile'];
    }

    if (home == null) {
      // Fallback to current directory if home not found (unlikely)
      return p.join(Directory.current.path, _globalDirName);
    }

    return p.join(home, _globalDirName);
  }
}
