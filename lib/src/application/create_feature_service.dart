import 'package:path/path.dart' as p;

import '../domain/entities/feature.dart';
import '../domain/entities/state_management_option.dart';
import '../domain/repositories/i_file_system.dart';
import '../utils/string_utils.dart';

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

    final featureRoot = featureRootPath(feature, outputDirectory: outputDirectory);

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
    await _createViewModelFiles(feature, outputDirectory: outputDirectory);
    await _createServiceFiles(feature, outputDirectory: outputDirectory);
    await _createStateManagementFiles(feature,
        outputDirectory: outputDirectory);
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

  /// Create state management files in the feature's logic folders — the
  /// 'viewmodels' folder for MVVM and the 'controllers' folder for MVC.
  Future<void> _createViewModelFiles(Feature feature,
      {String? outputDirectory}) async {
    final featureRoot =
        featureRootPath(feature, outputDirectory: outputDirectory);

    final logicFolders = feature.resolvedFolders.where((folder) {
      final lowerFolder = folder.toLowerCase();
      return lowerFolder.contains('viewmodel') ||
          lowerFolder.contains('controller');
    }).toList();

    for (final folder in logicFolders) {
      await _createStateManagementFilesInFolder(
        p.join(featureRoot, folder),
        feature,
      );
    }
  }

  /// Create the set of state management files matching the feature's state
  /// management choice inside the given folder.
  Future<void> _createStateManagementFilesInFolder(
      String folderPath, Feature feature) async {
    final name = feature.snakeCaseName;
    switch (feature.stateManagement.name) {
      case 'bloc':
        await _createEmptyFile(folderPath, '${name}_bloc.dart');
        await _createEmptyFile(folderPath, '${name}_event.dart');
        await _createEmptyFile(folderPath, '${name}_state.dart');
        break;
      case 'cubit':
        await _createEmptyFile(folderPath, '${name}_cubit.dart');
        await _createEmptyFile(folderPath, '${name}_state.dart');
        break;
      case 'provider':
        await _createEmptyFile(folderPath, '${name}_provider.dart');
        break;
      case 'riverpod':
        await _createEmptyFile(folderPath, '${name}_provider.dart');
        break;
      case 'getx':
        await _createEmptyFile(folderPath, '${name}_controller.dart');
        break;
    }
  }

  /// Helper method to create an empty file
  Future<void> _createEmptyFile(String folderPath, String fileName) async {
    final filePath = p.join(folderPath, fileName);
    if (!await fileSystem.fileExists(filePath)) {
      await fileSystem.writeFile(filePath, '');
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

  /// Create state management files
  Future<void> _createStateManagementFiles(Feature feature,
      {String? outputDirectory}) async {
    final featureRoot =
        featureRootPath(feature, outputDirectory: outputDirectory);
    final stateFolder = feature.stateManagement.folderName;

    // Find the actual path for state management in the resolved folders
    // It might be 'bloc', 'presentation/bloc', 'core/state/bloc', etc.
    String? relativeStatePath;

    for (final folder in feature.resolvedFolders) {
      if (folder.endsWith(stateFolder) || folder.endsWith('${stateFolder}s')) {
        // Basic matching: if folder ends with 'bloc' or 'blocs'
        relativeStatePath = folder;
        break;
      }
    }

    // If not found, default to presentation layer (legacy behavior)
    // but ensure directory exists.
    // But typically if it's not in resolvedFolders, createFeatureFolders won't have created it.
    relativeStatePath ??= p.join('presentation', stateFolder);

    final targetPath = p.join(featureRoot, relativeStatePath);

    // Ensure target directory exists (in case it wasn't in the template but we defaulted to it)
    if (!await fileSystem.directoryExists(targetPath)) {
      await fileSystem.createDirectory(targetPath);
    }

    // Create main state management file
    await _createMainStateFile(
      targetPath,
      feature.snakeCaseName,
      feature.stateManagement,
    );

    final smName = feature.stateManagement.name.toLowerCase();

    // Create additional files for BLoC/Cubit
    if (smName == 'bloc') {
      await _createBlocEventFile(targetPath, feature.snakeCaseName);
      await _createBlocStateFile(targetPath, feature.snakeCaseName);
    }
    if (smName == 'cubit') {
      await _createCubitStateFile(targetPath, feature.snakeCaseName);
    }
  }

  Future<void> _createMainStateFile(
    String basePath,
    String featureName,
    StateManagementOption stateManagement,
  ) async {
    final fileName = _getStateFileName(featureName, stateManagement);
    final filePath = p.join(basePath, fileName);

    if (!await fileSystem.fileExists(filePath)) {
      await fileSystem.writeFile(filePath, '');
    }
  }

  Future<void> _createBlocEventFile(String basePath, String featureName) async {
    final filePath = p.join(basePath, '${featureName}_event.dart');
    if (!await fileSystem.fileExists(filePath)) {
      await fileSystem.writeFile(filePath, '');
    }
  }

  Future<void> _createBlocStateFile(String basePath, String featureName) async {
    final filePath = p.join(basePath, '${featureName}_state.dart');
    if (!await fileSystem.fileExists(filePath)) {
      await fileSystem.writeFile(filePath, '');
    }
  }

  Future<void> _createCubitStateFile(
      String basePath, String featureName) async {
    final filePath = p.join(basePath, '${featureName}_state.dart');
    if (!await fileSystem.fileExists(filePath)) {
      await fileSystem.writeFile(filePath, '');
    }
  }

  String _getStateFileName(
    String featureName,
    StateManagementOption stateManagement,
  ) {
    switch (stateManagement.name) {
      case 'bloc':
        return '${featureName}_bloc.dart';
      case 'cubit':
        return '${featureName}_cubit.dart';
      default:
        // Remove plural 's' if exists
        final singular = stateManagement.folderName.endsWith('s')
            ? stateManagement.folderName.substring(
                0,
                stateManagement.folderName.length - 1,
              )
            : stateManagement.folderName;
        return '${featureName}_$singular.dart';
    }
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
