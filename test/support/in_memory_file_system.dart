import 'package:flutter_feature_maker/src/domain/repositories/i_file_system.dart';
import 'package:path/path.dart' as p;

/// In-memory [IFileSystem] for fast, side-effect-free tests.
class InMemoryFileSystem implements IFileSystem {
  final Set<String> _dirs = {};
  final Map<String, String> _files = {};

  /// Absolute-ish keys are normalized so `a/b` and `a/./b` compare equal.
  String _norm(String path) => p.normalize(path);

  /// All file paths that have been written, sorted for stable assertions.
  List<String> get files => _files.keys.toList()..sort();

  /// All directory paths that have been created, sorted.
  List<String> get directories => _dirs.toList()..sort();

  String contentOf(String path) => _files[_norm(path)]!;

  @override
  Future<void> createDirectory(String path) async {
    // Real implementations create parents recursively, so register ancestors.
    var current = _norm(path);
    while (true) {
      _dirs.add(current);
      final parent = p.dirname(current);
      if (parent == current) break;
      current = parent;
    }
  }

  @override
  Future<bool> directoryExists(String path) async {
    return _dirs.contains(_norm(path));
  }

  @override
  Future<void> writeFile(String path, String content) async {
    final norm = _norm(path);
    _files[norm] = content;
    // A written file implies its parent directory exists.
    _dirs.add(p.dirname(norm));
  }

  @override
  Future<bool> fileExists(String path) async {
    return _files.containsKey(_norm(path));
  }

  @override
  Future<String> readFile(String path) async {
    final norm = _norm(path);
    if (!_files.containsKey(norm)) {
      throw StateError('File not found: $path');
    }
    return _files[norm]!;
  }

  @override
  Future<List<String>> getDirectoryStructure(String path) async {
    final root = _norm(path);
    return _dirs.where((d) => p.isWithin(root, d)).toList()..sort();
  }
}
