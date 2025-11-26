import '../domain/entities/template.dart';
import '../domain/repositories/i_template_repository.dart';
import '../utils/path_validator.dart';

/// Service for saving custom templates
class SaveTemplateService {
  final ITemplateRepository repository;

  SaveTemplateService({required this.repository});

  /// Validate template name
  Future<String?> validateTemplateName(String name) async {
    if (name.isEmpty) {
      return 'Template name cannot be empty';
    }

    // Check if it's a built-in template
    final builtInTemplates = repository.getBuiltInTemplates();
    if (builtInTemplates.any((t) => t.name == name)) {
      return 'Cannot use built-in template name: $name';
    }

    return null;
  }

  /// Check if template already exists
  Future<bool> templateExists(String name) async {
    return repository.templateExists(name);
  }

  /// Validate individual folder path
  String? validateFolderPath(String path) {
    return PathValidator.validatePath(path);
  }

  /// Detect duplicate paths in the folder list
  List<String> detectDuplicatePaths(List<String> folders) {
    return PathValidator.detectDuplicates(folders);
  }

  /// Validate folder paths
  Map<String, String> validateFolders(List<String> folders) {
    final errors = <String, String>{};

    if (folders.isEmpty) {
      errors['general'] = 'At least one folder path is required';
      return errors;
    }

    // Validate each path
    final pathErrors = PathValidator.validatePaths(folders);
    errors.addAll(pathErrors);

    return errors;
  }

  /// Save a new template
  Future<void> saveTemplate(String name, List<String> folders) async {
    final template = Template(
      name: name,
      folders: folders,
      isBuiltIn: false,
    );

    await repository.saveTemplate(template);
  }
}
