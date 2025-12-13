import 'dart:convert';

import '../domain/entities/storage_scope.dart';
import '../domain/repositories/i_config_repository.dart';
import 'storage_service.dart';

/// JSON file-based configuration repository with dual storage support
class JsonConfigRepository implements IConfigRepository {
  final StorageService storageService;
  final String configFileName;

  JsonConfigRepository({
    StorageService? storageService,
    this.configFileName = '.feature_maker_config.json',
  }) : storageService = storageService ?? StorageService();

  @override
  Future<Map<String, dynamic>> loadConfig({StorageScope? scope}) async {
    // If scope is specified, load only that scope
    if (scope != null) {
      return _loadConfigFromScope(scope);
    }

    // Otherwise cascade: Local overrides Global
    // 1. Load Global
    // 2. Load Local
    // 3. Merge (Local overwrites Global keys)

    final globalConfig = await _loadConfigFromScope(StorageScope.global);
    final localConfig = await _loadConfigFromScope(StorageScope.local);

    return {...globalConfig, ...localConfig};
  }

  Future<Map<String, dynamic>> _loadConfigFromScope(StorageScope scope) async {
    // Use the correct filename based on scope
    // Global: config.json (cleaner name for global storage)
    // Local: .feature_maker_config.json (hidden file for project root)
    final filename =
        scope == StorageScope.global ? 'config.json' : configFileName;

    final file = await storageService.getFile(filename, scope);

    if (!await file.exists()) {
      return {};
    }

    try {
      final contents = await file.readAsString();
      final json = jsonDecode(contents) as Map<String, dynamic>;
      return json;
    } catch (e) {
      return {};
    }
  }

  @override
  Future<void> saveConfig(Map<String, dynamic> config,
      {required StorageScope scope}) async {
    final filename =
        scope == StorageScope.global ? 'config.json' : configFileName;
    final file = await storageService.getFile(filename, scope);

    final json = jsonEncode(config);
    await file.writeAsString(json);
  }

  @override
  Future<bool> configExists({StorageScope? scope}) async {
    if (scope != null) {
      final filename =
          scope == StorageScope.global ? 'config.json' : configFileName;
      final file = await storageService.getFile(filename, scope);
      return file.exists();
    }

    // Check either
    return (await configExists(scope: StorageScope.local)) ||
        (await configExists(scope: StorageScope.global));
  }

  @override
  Future<void> deleteConfig({required StorageScope scope}) async {
    final filename =
        scope == StorageScope.global ? 'config.json' : configFileName;
    final file = await storageService.getFile(filename, scope);

    if (await file.exists()) {
      await file.delete();
    }
  }
}
