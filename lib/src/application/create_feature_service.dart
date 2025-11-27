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

  /// Create all folders for a feature
  Future<List<String>> createFeatureFolders(Feature feature) async {
    final createdPaths = <String>[];

    for (final folder in feature.resolvedFolders) {
      final fullPath = p.join(
        basePath,
        'features',
        feature.snakeCaseName,
        folder,
      );

      if (!await fileSystem.directoryExists(fullPath)) {
        await fileSystem.createDirectory(fullPath);
        createdPaths.add(fullPath);
      }
    }

    return createdPaths;
  }

  /// Create example files for a feature
  Future<void> createExampleFiles(Feature feature) async {
    await _createScreenFiles(feature);
    await _createStateManagementFiles(feature);
  }

  /// Create screen files in all folders that contain 'view', or 'screens'
  Future<void> _createScreenFiles(Feature feature) async {
    // Find all folders that should have screen files
    final screenFolders = feature.resolvedFolders.where((folder) {
      final lowerFolder = folder.toLowerCase();
      return lowerFolder.contains('view') || lowerFolder.contains('screen');
    }).toList();

    // Create a screen file in each applicable folder
    for (final folder in screenFolders) {
      try {
        final screenPath = p.join(
          basePath,
          'features',
          feature.snakeCaseName,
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
      } catch (_) {
        // Folder might not exist yet, silently skip
      }
    }
  }

  /// Create state management files
  Future<void> _createStateManagementFiles(Feature feature) async {
    try {
      final stateFolder = feature.stateManagement.folderName;
      final basePath = p.join(
        this.basePath,
        'features',
        feature.snakeCaseName,
        'presentation',
        stateFolder,
      );

      // Create main state management file
      await _createMainStateFile(
        basePath,
        feature.snakeCaseName,
        feature.stateManagement,
      );

      // Create additional files for BLoC/Cubit
      if (feature.stateManagement.name == 'bloc') {
        await _createBlocEventFile(basePath, feature.snakeCaseName);
        await _createBlocStateFile(basePath, feature.snakeCaseName);
      }
      if (feature.stateManagement.name == 'cubit') {
        await _createCubitStateFile(basePath, feature.snakeCaseName);
      }
    } catch (_) {
      // State management folder might not exist in template, silently skip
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
      if (folder == '{STATE_MANAGEMENT}') {
        return 'presentation/${stateManagement.folderName}';
      }
      return folder;
    }).toList();
  }
}
