import 'package:path/path.dart' as p;

import '../domain/entities/feature.dart';
import '../domain/entities/state_management_option.dart';
import '../domain/repositories/i_file_system.dart';
import '../utils/string_utils.dart';
import 'state_management_boilerplate.dart';

/// Service for creating feature folders and files
class CreateFeatureService {
  final IFileSystem fileSystem;
  final String basePath;

  CreateFeatureService({required this.fileSystem, this.basePath = 'lib'});

  /// The root directory where the feature will be generated.
  String featureRootPath(Feature feature, {String? outputDirectory}) {
    final rootDir = outputDirectory ?? p.join(basePath, 'features');
    return p.join(rootDir, feature.snakeCaseName);
  }

  /// Whether the feature's root directory already exists.
  Future<bool> featureExists(Feature feature, {String? outputDirectory}) {
    return fileSystem.directoryExists(
      featureRootPath(feature, outputDirectory: outputDirectory),
    );
  }

  /// Create all folders for a feature
  Future<List<String>> createFeatureFolders(Feature feature,
      {String? outputDirectory}) async {
    final createdPaths = <String>[];

    final featureRoot =
        featureRootPath(feature, outputDirectory: outputDirectory);

    for (final folder in feature.resolvedFolders) {
      final fullPath = p.join(featureRoot, folder);

      if (!await fileSystem.directoryExists(fullPath)) {
        await fileSystem.createDirectory(fullPath);
        createdPaths.add(fullPath);
      }
    }

    return createdPaths;
  }

  /// Create example files for a feature
  Future<void> createExampleFiles(Feature feature,
      {String? outputDirectory}) async {
    await _createScreenFiles(feature, outputDirectory: outputDirectory);
    await _createServiceFiles(feature, outputDirectory: outputDirectory);
    await _createStateFiles(feature, outputDirectory: outputDirectory);
  }

  /// Create screen files in folders containing 'view' or 'screens' (but NOT 'viewmodels')
  Future<void> _createScreenFiles(Feature feature,
      {String? outputDirectory}) async {
    final featureRoot =
        featureRootPath(feature, outputDirectory: outputDirectory);

    // Find all folders that should have screen files
    final screenFolders = feature.resolvedFolders.where((folder) {
      final lowerFolder = folder.toLowerCase();
      // Exclude 'viewmodels' - they contain state management logic, not UI
      if (lowerFolder.contains('viewmodel')) {
        return false;
      }
      // Include folders with 'view' or 'screen'
      return lowerFolder.contains('view') || lowerFolder.contains('screen');
    }).toList();

    // Create a screen file in each applicable folder
    for (final folder in screenFolders) {
      final screenPath = p.join(
        featureRoot,
        folder,
        '${feature.snakeCaseName}_screen.dart',
      );

      final screenClassName = StringUtils.toPascalCase(
        '${feature.snakeCaseName}_screen',
      );

      final content = '''import 'package:flutter/material.dart';

class $screenClassName extends StatelessWidget {
  const $screenClassName({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('$screenClassName'),
      ),
    );
  }
}
''';

      if (!await fileSystem.fileExists(screenPath)) {
        await fileSystem.writeFile(screenPath, content);
      }
    }
  }

  /// Create Service files in 'services' folders (for MVVM)
  Future<void> _createServiceFiles(Feature feature,
      {String? outputDirectory}) async {
    final featureRoot =
        featureRootPath(feature, outputDirectory: outputDirectory);

    // Find all services folders
    final serviceFolders = feature.resolvedFolders.where((folder) {
      final lowerFolder = folder.toLowerCase();
      return lowerFolder.contains('service');
    }).toList();

    // Create a Service file in each applicable folder
    for (final folder in serviceFolders) {
      final servicePath = p.join(
        featureRoot,
        folder,
        '${feature.snakeCaseName}_service.dart',
      );

      final serviceClassName = StringUtils.toPascalCase(
        '${feature.snakeCaseName}_service',
      );

      final content = '''/// Service for ${feature.snakeCaseName}
/// Handles data operations and business logic
class $serviceClassName {
  // TODO: Add your dependencies here (repositories, APIs, etc.)
  
  // Example:
  // final ApiClient _apiClient;
  // 
  // $serviceClassName(this._apiClient);
  
  // TODO: Add your service methods here
  
  // Example:
  // Future<List<Data>> fetchData() async {
  //   try {
  //     final response = await _apiClient.get('/endpoint');
  //     return response.data;
  //   } catch (e) {
  //     throw Exception('Failed to fetch data: \$e');
  //   }
  // }
}
''';

      if (!await fileSystem.fileExists(servicePath)) {
        await fileSystem.writeFile(servicePath, content);
      }
    }
  }

  /// Generate the state-management source files into the feature's single
  /// state folder, using [StateManagementBoilerplate] for the file contents.
  ///
  /// Both layouts funnel through here: Clean-style templates expose the folder
  /// via the `{STATE_MANAGEMENT}` placeholder (e.g. `presentation/bloc`), while
  /// MVC/MVVM keep their logic in `controllers/`/`viewmodels/`. If a template
  /// has neither, no state files are generated (nothing is invented).
  Future<void> _createStateFiles(Feature feature,
      {String? outputDirectory}) async {
    final relativeStateFolder = _resolveStateFolder(feature);
    if (relativeStateFolder == null) {
      return;
    }

    final featureRoot =
        featureRootPath(feature, outputDirectory: outputDirectory);
    final targetPath = p.join(featureRoot, relativeStateFolder);

    final files = StateManagementBoilerplate.filesFor(
      feature.stateManagement,
      feature.snakeCaseName,
    );

    for (final entry in files.entries) {
      final filePath = p.join(targetPath, entry.key);
      if (!await fileSystem.fileExists(filePath)) {
        await fileSystem.writeFile(filePath, entry.value);
      }
    }
  }

  /// Resolve the single folder that should hold the state-management files.
  ///
  /// Preference order:
  /// 1. A folder produced from the `{STATE_MANAGEMENT}` placeholder — i.e. one
  ///    whose last segment is the option's folder name (Clean / CLEAN_SIMPLE).
  /// 2. The pattern's logic folder — `controllers/` (MVC) or `viewmodels/`
  ///    (MVVM). Returns null when neither exists.
  String? _resolveStateFolder(Feature feature) {
    final smFolder = feature.stateManagement.folderName;
    for (final folder in feature.resolvedFolders) {
      if (folder == smFolder || folder.endsWith('/$smFolder')) {
        return folder;
      }
    }
    for (final folder in feature.resolvedFolders) {
      final lower = folder.toLowerCase();
      if (lower == 'controllers' ||
          lower.endsWith('/controllers') ||
          lower == 'viewmodels' ||
          lower.endsWith('/viewmodels')) {
        return folder;
      }
    }
    return null;
  }

  /// Replace {STATE_MANAGEMENT} placeholder with actual folder
  List<String> replacePlaceholder(
    List<String> folders,
    StateManagementOption stateManagement,
  ) {
    return folders.map((folder) {
      // If the folder contains {STATE_MANAGEMENT}, replace it
      if (folder.contains('{STATE_MANAGEMENT}')) {
        return folder.replaceAll(
            '{STATE_MANAGEMENT}', stateManagement.folderName);
      }
      return folder;
    }).toList();
  }
}
