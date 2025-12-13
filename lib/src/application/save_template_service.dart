import '../domain/entities/storage_scope.dart';
import '../domain/entities/template.dart';
import '../domain/repositories/i_file_system.dart';
import '../domain/repositories/i_template_repository.dart';
import '../utils/path_validator.dart';

/// Service for saving custom templates
class SaveTemplateService {
  final ITemplateRepository repository;
  final IFileSystem fileSystem;

  SaveTemplateService({
    required this.repository,
    required this.fileSystem,
  });

  /// Create template from existing feature folder
  Future<List<String>> createTemplateFromFeature(String featurePath) async {
    if (!await fileSystem.directoryExists(featurePath)) {
      throw Exception('Feature directory not found: $featurePath');
    }

    // Get all directories relative to feature root
    final folders = await fileSystem.getDirectoryStructure(featurePath);

    // Filter out unwanted folders (like build, .git, etc.)
    // Note: getDirectoryStructure already filters hidden folders
    return folders
        .where((f) => !f.startsWith('build/') && f != 'build')
        .toList();
  }

  /// Detect potential state management folders
  /// Returns a map of folder path -> state management type
  Map<String, String> detectStateManagement(List<String> folders) {
    final detected = <String, String>{};

    for (final folder in folders) {
      final lower = folder.toLowerCase();
      if (lower.endsWith('/bloc') || lower == 'bloc') {
        detected[folder] = 'bloc';
      } else if (lower.endsWith('/cubit') || lower == 'cubit') {
        detected[folder] = 'cubit';
      } else if (lower.endsWith('/provider') || lower == 'provider') {
        detected[folder] = 'provider';
      } else if (lower.endsWith('/riverpod') || lower == 'riverpod') {
        detected[folder] = 'riverpod';
      } else if (lower.endsWith('/getx') || lower == 'getx') {
        detected[folder] = 'getx';
      } else if (lower.endsWith('/controllers') || lower == 'controllers') {
        // Could be GetX or MVC, let's assume generic controller
        detected[folder] = 'controller';
      } else if (lower.endsWith('/viewmodels') || lower == 'viewmodels') {
        detected[folder] = 'viewmodel';
      }
    }

    return detected;
  }

  /// Validate template name
  Future<String?> validateTemplateName(String name) async {
    // Basic validation using PathValidator
    final error = PathValidator.validateTemplateName(name);
    if (error != null) {
      return error;
    }

    // Check if it's a built-in template
    final builtInTemplates = repository.getBuiltInTemplates();
    if (builtInTemplates.any((t) => t.name == name)) {
      return 'Cannot use built-in template name: $name';
    }

    return null;
  }

  /// Check if template already exists
  Future<bool> templateExists(String name, {StorageScope? scope}) async {
    return repository.templateExists(name, scope: scope);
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
  Future<void> saveTemplate(
    String name,
    List<String> folders, {
    String? description,
    required StorageScope scope,
  }) async {
    final template = Template(
      name: name,
      folders: folders,
      isBuiltIn: false,
      description: description,
    );

    await repository.saveTemplate(template, scope: scope);
  }
}
