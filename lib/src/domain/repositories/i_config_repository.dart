/// Repository interface for configuration management
abstract class IConfigRepository {
  /// Load configuration from file
  Future<Map<String, dynamic>> loadConfig();

  /// Save configuration to file
  Future<void> saveConfig(Map<String, dynamic> config);

  /// Check if config file exists
  Future<bool> configExists();

  /// Delete config file
  Future<void> deleteConfig();
}
