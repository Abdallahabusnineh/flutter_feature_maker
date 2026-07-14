import 'dart:io';

/// Utility class for validating folder paths
class PathValidator {
  // Invalid characters for Windows paths
  static const _windowsInvalidChars = ['<', '>', ':', '"', '|', '?', '*'];

  // Invalid characters for Unix paths (null character)
  static const _unixInvalidChars = ['\x00'];

  /// Validates a template name
  /// Returns null if valid, or an error message if invalid
  static String? validateTemplateName(String name) {
    if (name.isEmpty) {
      return 'Template name cannot be empty';
    }

    if (name.length < 3) {
      return 'Template name must be at least 3 characters long';
    }

    if (name.length > 50) {
      return 'Template name must be less than 50 characters long';
    }

    // Check for invalid characters (allow alphanumeric, underscore, hyphen, and spaces)
    final validRegex = RegExp(r'^[a-zA-Z0-9_ -]+$');
    if (!validRegex.hasMatch(name)) {
      return 'Template name contains invalid characters.\n'
          '   Allowed: letters, numbers, spaces, underscores (_), and hyphens (-)';
    }

    return null;
  }

  /// Validates a feature name
  /// Returns null if valid, or an error message if invalid
  static String? validateFeatureName(String name) {
    final trimmed = name.trim();

    if (trimmed.isEmpty) {
      return 'Feature name cannot be empty';
    }

    // Allow letters, numbers, spaces, underscores, and hyphens
    final validRegex = RegExp(r'^[a-zA-Z0-9_ -]+$');
    if (!validRegex.hasMatch(trimmed)) {
      return 'Feature name contains invalid characters.\n'
          '   Allowed: letters, numbers, spaces, underscores (_), and hyphens (-)';
    }

    // Must contain at least one alphanumeric character, otherwise the
    // snake_case conversion would produce an empty folder name.
    if (!RegExp(r'[a-zA-Z0-9]').hasMatch(trimmed)) {
      return 'Feature name must contain at least one letter or number';
    }

    return null;
  }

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
      return 'Path "$path" is absolute.\n'
          '   Please use a relative path (e.g., "data/models" instead of "/data/models")';
    }

    if (path.endsWith('/') || path.endsWith('\\')) {
      return 'Path "$path" should not end with a slash.\n'
          '   Remove the trailing slash (e.g., "data/models" instead of "data/models/")';
    }

    // Check for double slashes
    if (path.contains('//') || path.contains('\\\\')) {
      return 'Path "$path" contains consecutive slashes.\n'
          '   Remove extra slashes (e.g., "data/models" instead of "data//models")';
    }

    // Check for backslashes (should use forward slashes)
    if (path.contains('\\')) {
      return 'Path "$path" uses backslashes.\n'
          '   Please use forward slashes (/) for all paths, even on Windows';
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
