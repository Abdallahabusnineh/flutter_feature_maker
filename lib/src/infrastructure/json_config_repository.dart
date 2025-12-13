import 'dart:convert';
import 'dart:io';

import '../domain/repositories/i_config_repository.dart';

/// JSON file-based configuration repository
class JsonConfigRepository implements IConfigRepository {
  final String configFilePath;

  JsonConfigRepository({
    this.configFilePath = '.feature_maker_config.json',
  });

  @override
  Future<Map<String, dynamic>> loadConfig() async {
    final file = File(configFilePath);

    if (!await file.exists()) {
      return {};
    }

    try {
      final contents = await file.readAsString();
      final json = jsonDecode(contents) as Map<String, dynamic>;
      return json;
    } catch (e) {
      // Return empty config if file is corrupted
      return {};
    }
  }

  @override
  Future<void> saveConfig(Map<String, dynamic> config) async {
    final file = File(configFilePath);
    final json = jsonEncode(config);
    await file.writeAsString(json);
  }

  @override
  Future<bool> configExists() async {
    final file = File(configFilePath);
    return file.exists();
  }

  @override
  Future<void> deleteConfig() async {
    final file = File(configFilePath);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
