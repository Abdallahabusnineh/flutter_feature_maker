import '../entities/template.dart';

/// Interface for template storage operations
abstract class ITemplateRepository {
  /// Load all saved custom templates
  Future<Map<String, Template>> loadCustomTemplates();

  /// Save a custom template
  Future<void> saveTemplate(Template template);

  /// Check if a template name already exists
  Future<bool> templateExists(String name);

  /// Get all templates (built-in + custom)
  Future<List<Template>> getAllTemplates();

  /// Get built-in templates
  List<Template> getBuiltInTemplates();
}

