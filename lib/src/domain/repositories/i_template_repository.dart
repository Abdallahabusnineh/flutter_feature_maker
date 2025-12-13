import '../entities/storage_scope.dart';
import '../entities/template.dart';

/// Interface for template storage operations
abstract class ITemplateRepository {
  /// Load all saved custom templates
  /// If scope is omitted, implementations should cascade (Local > Global)
  Future<Map<String, Template>> loadCustomTemplates({StorageScope? scope});

  /// Save a custom template
  Future<void> saveTemplate(Template template, {required StorageScope scope});

  /// Delete a custom template by name
  /// If scope is provided, only delete from that scope
  /// If scope is omitted, cascading delete (try to delete from local, if not found then global)
  Future<void> deleteTemplate(String name, {StorageScope? scope});

  /// Check if a template name already exists
  Future<bool> templateExists(String name, {StorageScope? scope});

  /// Get all templates (built-in + custom)
  Future<List<Template>> getAllTemplates();

  /// Get built-in templates
  List<Template> getBuiltInTemplates();
}
