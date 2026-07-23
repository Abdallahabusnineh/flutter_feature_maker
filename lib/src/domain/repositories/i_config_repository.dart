import '../entities/storage_scope.dart';

/// Repository interface for configuration management
abstract class IConfigRepository {
  /// Load configuration from file
  /// If scope is omitted, implementations should cascade (Local > Global)
  Future<Map<String, dynamic>> loadConfig({StorageScope? scope});

  /// Save configuration to file
  Future<void> saveConfig(Map<String, dynamic> config,
      {required StorageScope scope});

  /// Check if config file exists
  Future<bool> configExists({StorageScope? scope});

  /// Delete config file
  Future<void> deleteConfig({required StorageScope scope});
}
