import '../../application/save_template_service.dart';
import '../../domain/entities/storage_scope.dart';
import '../../domain/repositories/i_user_input.dart';
import '../../utils/path_validator.dart';
import '../colors.dart';
import 'base_command.dart';

/// Command to save a new template
class SaveTemplateCommand extends BaseCommand {
  final IUserInput userInput;
  final SaveTemplateService saveTemplateService;

  SaveTemplateCommand({
    required super.printer,
    required this.userInput,
    required this.saveTemplateService,
  }) {
    argParser.addFlag(
      'global',
      abbr: 'g',
      help: 'Save template globally (user home)',
      negatable: false,
    );

    argParser.addFlag(
      'local',
      abbr: 'l',
      help: 'Save template locally (project)',
      negatable: false,
    );
  }

  @override
  Future<void> execute() async {
    try {
      // Determine storage scope
      final scope = await _getStorageScope();
      if (scope == null) return;

      // Get template name
      final name = await _getTemplateName();
      if (name == null) {
        return;
      }

      // Check if template exists
      if (await saveTemplateService.templateExists(name, scope: scope)) {
        final shouldOverwrite = userInput.confirm(
          CliColors.yellow(
              '⚠️  Template "$name" already exists in ${scope.name} storage. Overwrite? (y/n): '),
        );
        if (!shouldOverwrite) {
          printer.info('Cancelled');
          return;
        }
      }

      // Choose creation method
      print('');
      print(CliColors.yellow('📝 How would you like to create your template?'));
      print('   1. Manual entry (type folder paths)');
      print('   2. Import from existing feature');

      String? choice;
      while (choice != '1' && choice != '2') {
        choice = userInput.prompt('> ');
        if (choice != '1' && choice != '2') {
          printer.error('Invalid option. Please enter 1 or 2.');
        }
      }

      List<String>? folders;
      String? detectedStateManagement;

      if (choice == '2') {
        final result = await _importFromFeature();
        folders = result?['folders'] as List<String>?;
        detectedStateManagement = result?['stateManagement'] as String?;
      } else {
        folders = _getFolders();
      }

      if (folders == null) {
        return;
      }

      // Get description (optional)
      final description = _getTemplateDescription();

      // Show preview
      _showPreview(name, folders, description, detectedStateManagement);

      // Confirm save
      final shouldSave = userInput.confirm(
        CliColors.yellow(
            '\n💾 Save this template to ${scope.name} storage? (y/n): '),
      );

      if (!shouldSave) {
        printer.info('Template not saved');
        return;
      }

      // Save template
      await saveTemplateService.saveTemplate(
        name,
        folders,
        description: description,
        stateManagement: detectedStateManagement,
        scope: scope,
      );
      printer.printTemplateSaved(name, folders, description: description);
      printer.info(
          'Saved to: ${scope == StorageScope.global ? "Global (~/.feature_maker/)" : "Local (./)"}');
    } catch (e) {
      printer.error('Failed to save template: $e');
    }
  }

  Future<StorageScope?> _getStorageScope() async {
    final global = argResults?['global'] as bool? ?? false;
    final local = argResults?['local'] as bool? ?? false;

    if (global && local) {
      printer.error('Cannot specify both --global and --local');
      return null;
    }

    if (global) return StorageScope.global;
    if (local) return StorageScope.local;

    // Prompt user
    print('');
    final choice = userInput.prompt(CliColors.yellow(
        '💾 Save globally (user home) or locally (project)? [G/l]: '));

    if (choice != null && choice.toLowerCase() == 'l') {
      return StorageScope.local;
    }
    return StorageScope.global; // Default to global
  }

  Future<Map<String, dynamic>?> _importFromFeature() async {
    print('');
    final featurePath = userInput.prompt(
      CliColors.yellow(
          '📂 Enter path to existing feature (e.g., lib/features/auth): '),
    );

    if (featurePath == null || featurePath.isEmpty) {
      printer.error('Feature path cannot be empty');
      return null;
    }

    try {
      printer.info('Scanning feature structure...');
      final folders =
          await saveTemplateService.createTemplateFromFeature(featurePath);

      if (folders.isEmpty) {
        printer.warning('No folders found in $featurePath');
        return null;
      }

      // Detect state management
      final detected = saveTemplateService.detectStateManagement(folders);
      final primaryStateManagement =
          saveTemplateService.detectPrimaryStateManagement(folders);

      if (detected.isNotEmpty && primaryStateManagement != null) {
        print('');
        printer.info(
            'Detected state management: ${CliColors.green(primaryStateManagement)}');
        print('   Folders:');
        for (final entry in detected.entries) {
          print('   • ${entry.key}');
        }
        print('');
        printer.info(
            'This template will automatically use "$primaryStateManagement" when creating features.');
        printer.info('The state management selection step will be skipped.');

        return {
          'folders': folders,
          'stateManagement': primaryStateManagement,
        };
      }

      // Check if template has {STATE_MANAGEMENT} placeholder
      final hasPlaceholder =
          folders.any((f) => f.contains('{STATE_MANAGEMENT}'));
      if (hasPlaceholder) {
        print('');
        printer.info('Template contains {STATE_MANAGEMENT} placeholder.');
        printer.info(
            'Users will be able to choose state management when creating features.');
      }

      return {
        'folders': folders,
        'stateManagement': null,
      };
    } catch (e) {
      printer.error('Failed to import feature: $e');
      return null;
    }
  }

  Future<String?> _getTemplateName() async {
    while (true) {
      final name =
          userInput.prompt(CliColors.yellow('📝 Enter template name: '));

      if (name == null || name.isEmpty) {
        printer.printValidationError(
          'Template name cannot be empty',
          suggestion: 'Enter a descriptive name like "my_custom_template"',
        );
        continue;
      }

      // Validate template name
      final error = await saveTemplateService.validateTemplateName(name);
      if (error != null) {
        printer.printValidationError(error);
        continue;
      }

      return name;
    }
  }

  List<String>? _getFolders() {
    print('');
    print(CliColors.yellow(
        '📁 Enter folder paths (one per line, press Enter twice to finish):'));
    print('');
    print(CliColors.cyan('💡 Common patterns:'));
    print(CliColors.cyan(
        '   • Simple:   data/models, data/services, {STATE_MANAGEMENT}, ui/screens'));
    print(CliColors.cyan(
        '   • Advanced: domain/entities, domain/usecases, data/repositories, {STATE_MANAGEMENT}'));
    print('');
    print(CliColors.green('🎯 Tips:'));
    print(CliColors.green(
        '   • Use {STATE_MANAGEMENT} for dynamic state management folder'));
    print(CliColors.green(
        '   • Paths are relative to lib/features/{feature_name}/'));
    print(CliColors.green('   • Use forward slashes (/) for nested folders'));
    print('');
    print(CliColors.yellow('📝 Your folders:'));

    final rawFolders = userInput.readMultipleLines('');

    if (rawFolders.isEmpty) {
      printer.error('At least one folder path is required');
      return null;
    }

    // Normalize each entry to be relative to lib/features/{feature_name}/ so
    // pasted full paths like "lib/features/user/data/models" become
    // "data/models". Surface any rewrites so the change isn't silent.
    final folders = <String>[];
    final rewrites = <String, String>{};
    for (final raw in rawFolders) {
      final normalized = PathValidator.normalizeTemplateFolder(raw);
      if (normalized.isEmpty) continue;
      folders.add(normalized);
      if (normalized != raw.trim()) {
        rewrites[raw.trim()] = normalized;
      }
    }

    if (folders.isEmpty) {
      printer.error('At least one folder path is required');
      return null;
    }

    if (rewrites.isNotEmpty) {
      print('');
      printer.info(
          'Rewrote ${rewrites.length} path(s) to be relative to lib/features/{feature_name}/:');
      rewrites.forEach((original, normalized) {
        print(CliColors.dim('   "$original" → "$normalized"'));
      });
    }

    // Validate folder paths
    final validationErrors = saveTemplateService.validateFolders(folders);
    if (validationErrors.isNotEmpty) {
      print('');
      print(CliColors.boldRed('❌ Invalid folder paths detected:'));
      print('');
      for (final entry in validationErrors.entries) {
        if (entry.key == 'general') {
          print(CliColors.red('   ${entry.value}'));
        } else {
          // Split error message by newline to format suggestions properly
          final lines = entry.value.split('\n');
          print(CliColors.red('   Path: "${entry.key}"'));
          print(CliColors.red('   Error: ${lines[0]}'));
          if (lines.length > 1) {
            for (var i = 1; i < lines.length; i++) {
              print(CliColors.yellow('   ${lines[i]}'));
            }
          }
          print('');
        }
      }
      return null;
    }

    // Check for duplicate paths
    final duplicates = saveTemplateService.detectDuplicatePaths(folders);
    if (duplicates.isNotEmpty) {
      print('');
      printer.warning('Duplicate paths detected:');
      for (final duplicate in duplicates) {
        print(CliColors.yellow('   • $duplicate'));
      }
      final shouldContinue = userInput.confirm(
        CliColors.yellow('\n⚠️  Continue with duplicates? (y/n): '),
      );
      if (!shouldContinue) {
        printer.info('Cancelled');
        return null;
      }
    }

    // Check if {STATE_MANAGEMENT} placeholder is used
    final hasPlaceholder = folders.any((f) => f.contains('{STATE_MANAGEMENT}'));
    if (!hasPlaceholder) {
      print('');
      print(CliColors.yellow('⚠️  No {STATE_MANAGEMENT} placeholder found.'));
      final shouldAdd = userInput.confirm(
        CliColors.yellow('   Add it now? (y/n): '),
      );
      if (shouldAdd) {
        print(CliColors.yellow(
            '📝 Enter path for state management (e.g., presentation/{STATE_MANAGEMENT}):'));
        final smPath = userInput.prompt('> ');
        if (smPath != null && smPath.isNotEmpty) {
          final normalized = PathValidator.normalizeTemplateFolder(smPath);
          if (normalized.isNotEmpty) {
            folders.add(normalized);
          }
        }
      }
    }

    return folders;
  }

  String? _getTemplateDescription() {
    print('');
    final description = userInput.prompt(
      CliColors.yellow(
          '📝 Enter template description (optional, press Enter to skip): '),
    );
    return (description == null || description.isEmpty) ? null : description;
  }

  void _showPreview(String name, List<String> folders, String? description,
      String? stateManagement) {
    print('');
    print(CliColors.boldGreen('📋 Template Preview: "$name"'));
    if (description != null && description.isNotEmpty) {
      print(CliColors.dim('   $description'));
    }
    print('');
    print(CliColors.cyan('Structure:'));
    print('lib/features/{feature_name}/');

    // Group folders by top-level directory
    final grouped = <String, List<String>>{};
    for (final folder in folders) {
      final parts = folder.split('/');
      final topLevel = parts[0];
      if (!grouped.containsKey(topLevel)) {
        grouped[topLevel] = [];
      }
      if (parts.length > 1) {
        grouped[topLevel]!.add(parts.sublist(1).join('/'));
      }
    }

    // Print tree structure
    final keys = grouped.keys.toList();
    for (var i = 0; i < keys.length; i++) {
      final key = keys[i];
      final isLast = i == keys.length - 1;
      final prefix = isLast ? '└── ' : '├── ';

      if (key == '{STATE_MANAGEMENT}') {
        print(
            '$prefix${CliColors.yellow('{state_management}/')}  ${CliColors.dim('← Will be replaced')}');
      } else {
        print('$prefix$key/');
      }

      final subFolders = grouped[key]!;
      for (var j = 0; j < subFolders.length; j++) {
        final subFolder = subFolders[j];
        final subIsLast = j == subFolders.length - 1;
        final subPrefix = isLast ? '    ' : '│   ';
        final subMarker = subIsLast ? '└── ' : '├── ';

        if (subFolder.contains('{STATE_MANAGEMENT}')) {
          print(
              '$subPrefix$subMarker${CliColors.yellow(subFolder)}  ${CliColors.dim('← Will be replaced')}');
        } else {
          print('$subPrefix$subMarker$subFolder/');
        }
      }
    }

    print('');
    final hasPlaceholder = folders.any((f) => f.contains('{STATE_MANAGEMENT}'));
    print(CliColors.dim('Total folders: ${folders.length}'));

    if (stateManagement != null) {
      print(CliColors.dim(
          'State management: ${CliColors.green(stateManagement)} ✓'));
    } else if (hasPlaceholder) {
      print(CliColors.dim('Uses state management: Yes ✓ (dynamic)'));
    } else {
      print(CliColors.dim('Uses state management: No ✗'));
    }
  }
}
