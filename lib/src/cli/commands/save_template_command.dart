import '../../application/save_template_service.dart';
import '../../domain/repositories/i_user_input.dart';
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
  });

  @override
  Future<void> execute() async {
    try {
      // Get template name
      final name = _getTemplateName();
      if (name == null) {
        return;
      }

      // Check if template exists
      if (await saveTemplateService.templateExists(name)) {
        final shouldOverwrite = userInput.confirm(
          CliColors.yellow(
              '⚠️  Template "$name" already exists. Overwrite? (y/n): '),
        );
        if (!shouldOverwrite) {
          printer.info('Cancelled');
          return;
        }
      }

      // Get folders
      final folders = _getFolders();
      if (folders == null) {
        return;
      }

      // Show preview
      _showPreview(name, folders);

      // Confirm save
      final shouldSave = userInput.confirm(
        CliColors.yellow('\n💾 Save this template? (y/n): '),
      );

      if (!shouldSave) {
        printer.info('Template not saved');
        return;
      }

      // Save template
      await saveTemplateService.saveTemplate(name, folders);
      printer.printTemplateSaved(name, folders);
    } catch (e) {
      printer.error('Failed to save template: $e');
    }
  }

  String? _getTemplateName() {
    final name = userInput.prompt(CliColors.yellow('📝 Enter template name: '));

    if (name == null || name.isEmpty) {
      printer.error('Template name cannot be empty');
      return null;
    }

    // Validate
    final error = saveTemplateService.validateTemplateName(name);
    error.then((err) {
      if (err != null) {
        printer.error(err);
      }
    });

    return name;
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

    final folders = userInput.readMultipleLines('');

    if (folders.isEmpty) {
      printer.error('At least one folder path is required');
      return null;
    }

    // Validate folder paths
    final validationErrors = saveTemplateService.validateFolders(folders);
    if (validationErrors.isNotEmpty) {
      print('');
      printer.error('Invalid folder paths detected:');
      for (final entry in validationErrors.entries) {
        if (entry.key == 'general') {
          print(CliColors.red('   • ${entry.value}'));
        } else {
          print(CliColors.red('   • "${entry.key}": ${entry.value}'));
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
          folders.add(smPath);
        }
      }
    }

    return folders;
  }

  void _showPreview(String name, List<String> folders) {
    print('');
    print(CliColors.boldGreen('📋 Template Preview: "$name"'));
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
    print(CliColors.dim(
        'Uses state management: ${hasPlaceholder ? "Yes ✓" : "No ✗"}'));
  }
}
