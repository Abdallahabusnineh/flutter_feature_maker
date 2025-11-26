import 'dart:io';

/// Utility class for validating folder paths
class PathValidator {
  // Invalid characters for Windows paths
  static const _windowsInvalidChars = ['<', '>', ':', '"', '|', '?', '*'];

  // Invalid characters for Unix paths (null character)
  static const _unixInvalidChars = ['\x00'];

  /// Validates a folder path and returns an error message if invalid
  /// Returns null if the path is valid
  static String? validatePath(String path) {
    if (path.isEmpty) {
      return 'Path cannot be empty';
    }

    // Check for invalid characters based on OS
    final invalidChars =
        Platform.isWindows ? _windowsInvalidChars : _unixInvalidChars;

    for (final char in invalidChars) {
      if (path.contains(char)) {
        return 'Path contains invalid character: "$char"';
      }
    }

    // Check for leading/trailing slashes
    if (path.startsWith('/') || path.startsWith('\\')) {
      return 'Path should be relative (do not start with / or \\)';
    }

    if (path.endsWith('/') || path.endsWith('\\')) {
      return 'Path should not end with / or \\';
    }

    // Check for double slashes
    if (path.contains('//') || path.contains('\\\\')) {
      return 'Path contains consecutive slashes';
    }

    // Check for backslashes (should use forward slashes)
    if (path.contains('\\')) {
      return 'Use forward slashes (/) instead of backslashes (\\)';
    }

    return null;
  }

  /// Validates multiple paths and returns a map of path to error message
  /// Only includes paths that have errors
  static Map<String, String> validatePaths(List<String> paths) {
    final errors = <String, String>{};

    for (final path in paths) {
      final error = validatePath(path);
      if (error != null) {
        errors[path] = error;
      }
    }

    return errors;
  }

  /// Detects duplicate paths (case-insensitive)
  /// Returns a list of duplicate paths
  static List<String> detectDuplicates(List<String> paths) {
    final seen = <String>{};
    final duplicates = <String>[];

    for (final path in paths) {
      final normalized = path.toLowerCase().trim();
      if (seen.contains(normalized)) {
        if (!duplicates.contains(path)) {
          duplicates.add(path);
        }
      } else {
        seen.add(normalized);
      }
    }

    return duplicates;
  }

  /// Checks if a path contains the state management placeholder
  static bool hasStateManagementPlaceholder(String path) {
    return path.contains('{STATE_MANAGEMENT}');
  }
}
