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
    final config = await repository.loadConfig();
    return config['basePath'] as String? ?? defaultBasePath;
  }

  /// Set the base path for feature creation
  Future<void> setBasePath(String path) async {
    final config = await repository.loadConfig();
    config['basePath'] = path;
    await repository.saveConfig(config);
  }

  /// Get all configuration
  Future<Map<String, dynamic>> getConfig() async {
    return repository.loadConfig();
  }

  /// Reset configuration to defaults
  Future<void> resetConfig() async {
    if (await repository.configExists()) {
      await repository.deleteConfig();
    }
  }

  /// Check if configuration file exists
  Future<bool> hasConfig() async {
    return repository.configExists();
  }
}
