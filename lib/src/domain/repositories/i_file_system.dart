/// Interface for file system operations
abstract class IFileSystem {
  /// Create a directory at the given path
  Future<void> createDirectory(String path);

  /// Check if a directory exists
  Future<bool> directoryExists(String path);

  /// Write content to a file
  Future<void> writeFile(String path, String content);

  /// Check if a file exists
  Future<bool> fileExists(String path);

  /// Read file content
  Future<String> readFile(String path);

  /// Get recursive directory structure relative to path
  Future<List<String>> getDirectoryStructure(String path);
}
