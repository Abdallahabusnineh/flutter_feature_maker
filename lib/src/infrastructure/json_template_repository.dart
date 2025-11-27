import 'dart:convert';
import 'dart:io';

import '../domain/entities/template.dart';
import '../domain/repositories/i_template_repository.dart';

/// JSON file-based template repository
class JsonTemplateRepository implements ITemplateRepository {
  final String templatesFilePath;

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
    this.templatesFilePath = '.feature_maker_templates.json',
  });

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
  Future<Map<String, Template>> loadCustomTemplates() async {
    final file = File(templatesFilePath);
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
                )
              : Template.fromJson(key, value as Map<String, dynamic>),
        ),
      );
    } catch (e) {
      // Return empty map if file is corrupted
      return {};
    }
  }

  @override
  Future<void> saveTemplate(Template template) async {
    final customTemplates = await loadCustomTemplates();
    customTemplates[template.name] = template;

    final Map<String, dynamic> jsonMap = customTemplates.map(
      (key, value) => MapEntry(key, value.toJson()),
    );

    final file = File(templatesFilePath);
    final json = jsonEncode(jsonMap);
    await file.writeAsString(json);
  }

  @override
  Future<bool> templateExists(String name) async {
    // Check built-in templates
    if (_builtInTemplates.containsKey(name)) {
      return true;
    }

    // Check custom templates
    final customTemplates = await loadCustomTemplates();
    return customTemplates.containsKey(name);
  }

  @override
  Future<List<Template>> getAllTemplates() async {
    final builtIn = getBuiltInTemplates();
    final custom = await loadCustomTemplates();

    return [...builtIn, ...custom.values];
  }

  @override
  Future<void> deleteTemplate(String name) async {
    // Check if it's a built-in template
    if (_builtInTemplates.containsKey(name)) {
      throw Exception('Cannot delete built-in template: $name');
    }

    // Load custom templates
    final customTemplates = await loadCustomTemplates();

    // Check if template exists
    if (!customTemplates.containsKey(name)) {
      throw Exception('Template not found: $name');
    }

    // Remove the template
    customTemplates.remove(name);

    // Save updated templates
    final Map<String, dynamic> jsonMap = customTemplates.map(
      (key, value) => MapEntry(key, value.toJson()),
    );

    final file = File(templatesFilePath);
    final json = jsonEncode(jsonMap);
    await file.writeAsString(json);
  }
}
