import 'dart:io';

import 'package:path/path.dart' as p;

import '../domain/entities/storage_scope.dart';

/// Service for managing storage paths
class StorageService {
  /// Folder name used for the global storage directory.
  static const String _appFolderName = 'feature_maker';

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

  /// Get the global storage path, using each OS's conventional config location.
  Future<String> _getGlobalPath() async {
    return resolveGlobalPath(
      operatingSystem: Platform.operatingSystem,
      environment: Platform.environment,
      fallbackDirectory: Directory.current.path,
    );
  }

  /// Resolve the global storage directory for a given platform and environment.
  ///
  /// Pure and side-effect free so the per-OS detection can be unit tested.
  /// Conventions used:
  ///   - Windows: `%APPDATA%\feature_maker` (falls back to `%USERPROFILE%`).
  ///   - macOS:   `~/Library/Application Support/feature_maker`.
  ///   - Linux/others: `$XDG_CONFIG_HOME/feature_maker`, else
  ///     `~/.config/feature_maker` (XDG Base Directory spec).
  /// If none of the expected variables are present, falls back to a
  /// `.feature_maker` folder under [fallbackDirectory].
  static String resolveGlobalPath({
    required String operatingSystem,
    required Map<String, String> environment,
    required String fallbackDirectory,
  }) {
    String? nonEmpty(String? value) =>
        (value != null && value.trim().isNotEmpty) ? value : null;

    switch (operatingSystem) {
      case 'windows':
        final base = nonEmpty(environment['APPDATA']) ??
            nonEmpty(environment['USERPROFILE']);
        if (base != null) return p.join(base, _appFolderName);
        break;
      case 'macos':
        final home = nonEmpty(environment['HOME']);
        if (home != null) {
          return p.join(
              home, 'Library', 'Application Support', _appFolderName);
        }
        break;
      default:
        // Linux and any other Unix-like OS follow the XDG spec.
        final xdg = nonEmpty(environment['XDG_CONFIG_HOME']);
        if (xdg != null) return p.join(xdg, _appFolderName);
        final home = nonEmpty(environment['HOME']);
        if (home != null) return p.join(home, '.config', _appFolderName);
    }

    // Last resort when no home/config variables are available.
    return p.join(fallbackDirectory, '.$_appFolderName');
  }
}
