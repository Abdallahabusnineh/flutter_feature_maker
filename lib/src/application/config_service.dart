import '../domain/entities/storage_scope.dart';
import '../domain/repositories/i_config_repository.dart';

/// Service for managing application configuration
class ConfigService {
  final IConfigRepository repository;

  // Default configuration values
  static const String defaultBasePath = 'lib/features';

  ConfigService({required this.repository});

  /// Get the base path for feature creation
  /// Returns configured path or default
  Future<String> getBasePath() async {
    // Only load from local scope as per user request to disable global config
    final config = await repository.loadConfig(scope: StorageScope.local);
    return config['basePath'] as String? ?? defaultBasePath;
  }

  /// Set the base path for feature creation
  Future<void> setBasePath(String path,
      {StorageScope scope = StorageScope.local}) async {
    // Load config for the specific scope to preserve other keys
    final config = await repository.loadConfig(scope: scope);
    config['basePath'] = path;
    await repository.saveConfig(config, scope: scope);
  }

  /// Get all configuration
  Future<Map<String, dynamic>> getConfig() async {
    return repository.loadConfig(); // Cascading load
  }

  /// Reset configuration to defaults
  Future<void> resetConfig({StorageScope scope = StorageScope.local}) async {
    if (await repository.configExists(scope: scope)) {
      await repository.deleteConfig(scope: scope);
    }
  }

  /// Check if configuration file exists
  Future<bool> hasConfig() async {
    return repository.configExists(); // Checks either
  }
}
