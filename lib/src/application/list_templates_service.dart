import '../domain/entities/template.dart';
import '../domain/repositories/i_template_repository.dart';

/// Service for listing templates
class ListTemplatesService {
  final ITemplateRepository repository;

  ListTemplatesService({required this.repository});

  /// Get all built-in templates
  List<Template> getBuiltInTemplates() {
    return repository.getBuiltInTemplates();
  }

  /// Get all custom templates
  Future<List<Template>> getCustomTemplates() async {
    final customMap = await repository.loadCustomTemplates();
    return customMap.values.toList();
  }

  /// Get all templates (built-in + custom)
  Future<List<Template>> getAllTemplates() async {
    return repository.getAllTemplates();
  }

  /// Find a template by name
  Future<Template?> findTemplateByName(String name) async {
    final allTemplates = await getAllTemplates();
    try {
      return allTemplates.firstWhere((t) => t.name == name);
    } catch (_) {
      return null;
    }
  }

  /// Find a template by index (1-based)
  Future<Template?> findTemplateByIndex(int index) async {
    final allTemplates = await getAllTemplates();
    if (index < 1 || index > allTemplates.length) {
      return null;
    }
    return allTemplates[index - 1];
  }
}

