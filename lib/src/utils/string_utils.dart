/// Utility functions for string manipulation
class StringUtils {
  /// Convert string to snake_case
  static String toSnakeCase(String input) {
    return input
        .replaceAllMapped(
          RegExp(r'([A-Z])'),
          (m) => '_${m[1]!.toLowerCase()}',
        )
        .replaceFirst(RegExp(r'^_'), '')
        .toLowerCase();
  }

  /// Convert string to PascalCase
  static String toPascalCase(String input) {
    return input
        .split(RegExp(r'[_\s-]+'))
        .map(
          (part) => part.isEmpty
              ? ''
              : part[0].toUpperCase() + part.substring(1).toLowerCase(),
        )
        .join();
  }
}

