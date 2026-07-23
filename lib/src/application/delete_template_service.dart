import '../domain/entities/storage_scope.dart';
import '../domain/entities/template.dart';
import '../domain/repositories/i_template_repository.dart';

/// Service for deleting custom templates
class DeleteTemplateService {
  final ITemplateRepository repository;

  DeleteTemplateService({required this.repository});

  /// Get all custom templates
  Future<List<Template>> getCustomTemplates() async {
    final customMap = await repository.loadCustomTemplates();
    return customMap.values.toList();
  }

  /// Validate that template can be deleted
  Future<String?> validateDeletion(String name, {StorageScope? scope}) async {
    // Check if it's a built-in template
    final builtInTemplates = repository.getBuiltInTemplates();
    if (builtInTemplates.any((t) => t.name == name)) {
      return 'Cannot delete built-in template: $name';
    }

    // Check if template exists
    final exists = await repository.templateExists(name, scope: scope);
    if (!exists) {
      return 'Template not found: $name';
    }

    return null;
  }

  /// Delete a template by name
  Future<void> deleteTemplate(String name, {StorageScope? scope}) async {
    await repository.deleteTemplate(name, scope: scope);
  }

  /// Find a custom template by name
  Future<Template?> findCustomTemplateByName(String name) async {
    final customTemplates = await repository.loadCustomTemplates();
    return customTemplates[name];
  }

  /// Find a custom template by index (1-based)
  Future<Template?> findCustomTemplateByIndex(int index) async {
    final customTemplates = await getCustomTemplates();
    if (index < 1 || index > customTemplates.length) {
      return null;
    }
    return customTemplates[index - 1];
  }
}
