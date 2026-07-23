import 'dart:convert';

import '../domain/entities/storage_scope.dart';
import '../domain/entities/template.dart';
import '../domain/repositories/i_template_repository.dart';
import 'storage_service.dart';

/// JSON file-based template repository with dual storage support
class JsonTemplateRepository implements ITemplateRepository {
  final StorageService storageService;
  final String templatesFileName;

  // Built-in templates with state management placeholder
  static const Map<String, List<String>> _builtInTemplates = {
    'Clean': [
      'domain/entities',
      'domain/repositories',
      'domain/usecases',
      'data/datasources',
      'data/models',
      'data/repositories',
      'presentation/{STATE_MANAGEMENT}',
      'presentation/screens',
      'presentation/widgets',
    ],
    'MVC': [
      'models',
      'view',
      'controllers',
    ],
    'MVVM': [
      'models',
      'view',
      'viewmodels',
      'services',
    ],
    'CLEAN_SIMPLE': [
      'data/models',
      'data/datasources',
      'data/repository',
      'presentation/{STATE_MANAGEMENT}',
      'presentation/screens',
      'presentation/widgets',
    ],
  };

  // Descriptions for built-in templates
  static const Map<String, String> _builtInDescriptions = {
    'Clean':
        'Full clean architecture with domain, data, and presentation layers',
    'MVC': 'Model-View-Controller pattern for simple features',
    'MVVM': 'Model-View-ViewModel pattern with services layer',
    'CLEAN_SIMPLE':
        'Simplified clean architecture with data and presentation layers',
  };

  JsonTemplateRepository({
    StorageService? storageService,
    this.templatesFileName = '.feature_maker_templates.json',
  }) : storageService = storageService ?? StorageService();

  @override
  List<Template> getBuiltInTemplates() {
    return _builtInTemplates.entries
        .map(
          (entry) => Template(
            name: entry.key,
            folders: List<String>.from(entry.value),
            isBuiltIn: true,
            description: _builtInDescriptions[entry.key],
          ),
        )
        .toList();
  }

  @override
  Future<Map<String, Template>> loadCustomTemplates(
      {StorageScope? scope}) async {
    // If scope specified, load only that scope
    if (scope != null) {
      return _loadTemplatesFromScope(scope);
    }

    // Otherwise cascade: Local overrides Global
    final globalTemplates = await _loadTemplatesFromScope(StorageScope.global);
    final localTemplates = await _loadTemplatesFromScope(StorageScope.local);

    return {...globalTemplates, ...localTemplates};
  }

  Future<Map<String, Template>> _loadTemplatesFromScope(
      StorageScope scope) async {
    final filename =
        scope == StorageScope.global ? 'templates.json' : templatesFileName;
    final file = await storageService.getFile(filename, scope);

    if (!await file.exists()) {
      return {};
    }

    try {
      final content = await file.readAsString();
      final json = jsonDecode(content) as Map<String, dynamic>;

      return json.map(
        (key, value) => MapEntry(
          key,
          // Support both old format (List) and new format (Map with folders + description)
          value is List
              ? Template(
                  name: key,
                  folders: List<String>.from(value),
                  isBuiltIn: false,
                  source: scope,
                )
              : Template.fromJson(key, value as Map<String, dynamic>,
                  source: scope),
        ),
      );
    } catch (e) {
      // A parse failure means the template file is corrupt. Surface it with the
      // path so the user can fix or delete it, rather than silently pretending
      // there are no custom templates.
      throw FormatException(
        'Failed to read ${scope.name} templates file "${file.path}": $e',
      );
    }
  }

  @override
  Future<void> saveTemplate(Template template,
      {required StorageScope scope}) async {
    final customTemplates = await _loadTemplatesFromScope(scope);
    customTemplates[template.name] = template;

    final Map<String, dynamic> jsonMap = customTemplates.map(
      (key, value) => MapEntry(key, value.toJson()),
    );

    final filename =
        scope == StorageScope.global ? 'templates.json' : templatesFileName;
    final file = await storageService.getFile(filename, scope);

    final json = jsonEncode(jsonMap);
    await file.writeAsString(json);
  }

  @override
  Future<bool> templateExists(String name, {StorageScope? scope}) async {
    // Check built-in templates
    if (_builtInTemplates.containsKey(name)) {
      return true;
    }

    // Check custom templates
    final customTemplates = await loadCustomTemplates(scope: scope);
    return customTemplates.containsKey(name);
  }

  @override
  Future<List<Template>> getAllTemplates() async {
    final builtIn = getBuiltInTemplates();
    final custom = await loadCustomTemplates();

    return [...builtIn, ...custom.values];
  }

  @override
  Future<void> deleteTemplate(String name, {StorageScope? scope}) async {
    // Check if it's a built-in template
    if (_builtInTemplates.containsKey(name)) {
      throw Exception('Cannot delete built-in template: $name');
    }

    // If scope is provided, strict deletion
    if (scope != null) {
      final customTemplates = await _loadTemplatesFromScope(scope);
      if (!customTemplates.containsKey(name)) {
        throw Exception('Template not found in $scope storage: $name');
      }
      await _deleteFromMapAndSave(name, customTemplates, scope);
      return;
    }

    // If no scope, try local first, then global (cascading support)
    // Actually, usually users want to delete specifically. But if we follow "delete what you see",
    // we should check where it exists.
    final localTemplates = await _loadTemplatesFromScope(StorageScope.local);
    if (localTemplates.containsKey(name)) {
      await _deleteFromMapAndSave(name, localTemplates, StorageScope.local);
      return;
    }

    final globalTemplates = await _loadTemplatesFromScope(StorageScope.global);
    if (globalTemplates.containsKey(name)) {
      await _deleteFromMapAndSave(name, globalTemplates, StorageScope.global);
      return;
    }

    throw Exception('Template not found: $name');
  }

  Future<void> _deleteFromMapAndSave(
      String name, Map<String, Template> templates, StorageScope scope) async {
    templates.remove(name);

    final Map<String, dynamic> jsonMap = templates.map(
      (key, value) => MapEntry(key, value.toJson()),
    );

    final filename =
        scope == StorageScope.global ? 'templates.json' : templatesFileName;
    final file = await storageService.getFile(filename, scope);

    final json = jsonEncode(jsonMap);
    await file.writeAsString(json);
  }
}
