import 'package:path/path.dart' as p;

import '../domain/entities/state_management_option.dart';
import '../domain/entities/storage_scope.dart';
import '../domain/entities/template.dart';
import 'colors.dart';

/// Handles formatted output to the terminal
class CliPrinter {
  /// Whether any error has been printed. Used by the runner to set a non-zero
  /// process exit code even when a command handles its own error and returns.
  bool hadError = false;

  /// Print success message
  void success(String message) {
    print(CliColors.boldGreen('✅ $message'));
  }

  /// Print error message
  void error(String message) {
    hadError = true;
    print(CliColors.boldRed('❌ $message'));
  }

  /// Print warning message
  void warning(String message) {
    print(CliColors.yellow('⚠️  $message'));
  }

  /// Print info message
  void info(String message) {
    print(CliColors.blue('ℹ️  $message'));
  }

  /// Print validation error with optional suggestion
  void printValidationError(String error, {String? suggestion}) {
    hadError = true;
    print('');
    print(CliColors.boldRed('❌ $error'));
    if (suggestion != null && suggestion.isNotEmpty) {
      print(CliColors.yellow('💡 Suggestion: $suggestion'));
    }
  }

  /// Print section header
  void header(String message) {
    print('\n${CliColors.boldGreen(message)}\n');
  }

  /// Print a colored path
  void pathCreated(String path) {
    print('${CliColors.green("✅ Created: ")}${_colorizePath(path)}');
  }

  /// Print path that already exists
  void pathExists(String path) {
    print('${CliColors.yellow("⚠️  Already exists: ")}${_colorizePath(path)}');
  }

  /// Print file created
  void fileCreated(String path, String type) {
    print('${CliColors.blue("📝 Created $type: ")}${_colorizePath(path)}');
  }

  /// Print help message
  void printHelp() {
    print('''
${CliColors.boldGreen('🚀 Flutter Feature Maker CLI')}

${CliColors.yellow('Usage:')}
  feature_maker <command> [arguments]

${CliColors.yellow('Commands:')}
  ${CliColors.boldGreen('create')}                     Generate a new feature using a template
  ${CliColors.boldGreen('config')}                     Manage tool configuration (e.g. feature path)
  ${CliColors.boldGreen('save-template --local')}    Save a custom template locally just for this project
  ${CliColors.boldGreen('save-template --global')}     Save a custom template globally for all projects 
  ${CliColors.boldGreen('list-templates')}             Show all available templates with their storage source
  ${CliColors.boldGreen('show-template')}              Show detailed information about a template
  ${CliColors.boldGreen('delete-template')}            Delete a custom template
  ${CliColors.boldGreen('list-state-management')}      Show all available state management options
  ${CliColors.boldGreen('version')}                    Show the installed version
  ${CliColors.boldGreen('help')}                       Show this help message

${CliColors.yellow('Examples:')}
  feature_maker create
  feature_maker create --name auth --template Clean --state bloc
  feature_maker create --path src/modules
  feature_maker config --set-path src/features
  feature_maker save-template --local
  feature_maker list-templates

${CliColors.yellow('Configuration:')}
  Manage where features are created.
  Local config:  ./.feature_maker_config.json

  • feature_maker config --set-path <path>    Set path for this project
  • feature_maker config --show               Show current configuration
  • feature_maker config --reset              Reset to defaults

${CliColors.yellow('State Management Options:')}
  • bloc      - BLoC pattern
  • cubit     - Cubit (simplified BLoC)
  • provider  - Provider package
  • riverpod  - Riverpod package
  • getx      - GetX framework

${CliColors.yellow('Built-in Templates:')}
  • Clean         - Full clean architecture
  • MVC           - Model View Controller
  • MVVM          - Model View ViewModel
  • CLEAN_SIMPLE  - Simplified clean architecture

${CliColors.yellow('Tips:')}
  • Use {STATE_MANAGEMENT} placeholder in custom templates
  • It will be replaced with your chosen state management folder
  • Feature files are created in: lib/features/<feature_name>/ (by default)
  • Override path with --path argument or config command

${CliColors.dim('Templates are saved in: .feature_maker_templates.json (Local) or your OS config dir under feature_maker/templates.json (Global)')}
  ''');
  }

  /// Print list of templates
  void printTemplates(List<Template> builtIn, List<Template> custom) {
    header('📚 All Available Templates:');

    if (builtIn.isNotEmpty) {
      print(CliColors.yellow('🔵 Built-in Templates:'));
      for (final template in builtIn) {
        _printTemplate(template);
      }
      print('');
    }

    if (custom.isNotEmpty) {
      print(CliColors.yellow('🟢 Custom Saved Templates:'));
      for (final template in custom) {
        _printTemplate(template);
      }
    }

    if (builtIn.isEmpty && custom.isEmpty) {
      warning('No templates found');
    }
  }

  void _printTemplate(Template template) {
    final hasPlaceholder =
        template.folders.any((f) => f.contains('{STATE_MANAGEMENT}'));
    final hasStateManagement =
        template.stateManagement != null || hasPlaceholder;
    final smIcon = hasStateManagement ? '✓' : '✗';
    final sourceTag = template.source == StorageScope.global
        ? ' (Global)'
        : template.source == StorageScope.local
            ? ' (Local)'
            : '';

    print('   • ${CliColors.cyan(template.name)}${CliColors.dim(sourceTag)} '
        '${CliColors.dim('(${template.folders.length} folders, SM: $smIcon)')}');

    if (template.description != null && template.description!.isNotEmpty) {
      // Truncate description if too long
      final desc = template.description!.length > 60
          ? '${template.description!.substring(0, 57)}...'
          : template.description!;
      print('     ${CliColors.dim(desc)}');
    }
  }

  /// Print list of state management options
  void printStateManagementOptions(List<StateManagementOption> options) {
    header('🎯 Available State Management Options:');
    for (final option in options) {
      print(CliColors.green('   ✓ ${option.name}'));
      print('      → Folder: ${option.folderName}');
      print(CliColors.dim('      → ${option.description}\n'));
    }
  }

  /// Print numbered list of templates for selection
  void printTemplateSelection(List<Template> templates) {
    print(CliColors.yellow('📚 Available templates:'));

    final builtIn = templates.where((t) => t.isBuiltIn).toList();
    final custom = templates.where((t) => !t.isBuiltIn).toList();

    if (builtIn.isNotEmpty) {
      print(CliColors.blue('   Built-in:'));
      for (var i = 0; i < templates.length; i++) {
        if (templates[i].isBuiltIn) {
          print('   ${i + 1}. ${CliColors.boldGreen(templates[i].name)}');
        }
      }
    }

    if (custom.isNotEmpty) {
      print(CliColors.blue('\n   Custom:'));
      for (var i = 0; i < templates.length; i++) {
        if (!templates[i].isBuiltIn) {
          print('   ${i + 1}. ${CliColors.green(templates[i].name)}');
        }
      }
    }
  }

  /// Print numbered list of state management options
  void printStateManagementSelection(List<StateManagementOption> options) {
    print(CliColors.yellow('🎯 Select State Management:'));
    for (var i = 0; i < options.length; i++) {
      print('   ${i + 1}. ${CliColors.boldGreen(options[i].name)}');
    }
  }

  /// Print saved template confirmation
  void printTemplateSaved(String name, List<String> folders,
      {String? description}) {
    print('');
    success('Template "$name" saved successfully!');
    if (description != null && description.isNotEmpty) {
      print(CliColors.dim('   $description'));
    }
    print(CliColors.green('📋 Folders:'));
    for (final folder in folders) {
      print('   • $folder');
    }
  }

  /// Print feature creation completion
  void printFeatureComplete(String featureName, String stateManagement) {
    print('');
    print(CliColors.boldGreen(
      '✨ Flutter feature "$featureName" created successfully with $stateManagement!',
    ));
  }

  /// Print detailed template information
  void printTemplateDetails(Template template) {
    print(CliColors.boldGreen('📋 Template Details: "${template.name}"'));
    print('');

    if (template.description != null && template.description!.isNotEmpty) {
      print('${CliColors.yellow('Description:')} ${template.description}');
      print('');
    }

    // Template type
    final type = template.isBuiltIn ? 'Built-in' : 'Custom';
    final typeColor = template.isBuiltIn ? CliColors.blue : CliColors.green;
    print('${CliColors.yellow('Type:')} ${typeColor(type)}');

    // Folder count
    print('${CliColors.yellow('Total Folders:')} ${template.folders.length}');

    // State management usage
    final hasPlaceholder =
        template.folders.any((f) => f.contains('{STATE_MANAGEMENT}'));
    final smStatus =
        hasPlaceholder ? CliColors.green('Yes ✓') : CliColors.dim('No ✗');
    print('${CliColors.yellow('Uses State Management:')} $smStatus');

    print('');
    print(CliColors.yellow('Folder Structure:'));
    print(CliColors.dim('lib/features/{feature_name}/'));

    // Group folders by top-level directory
    final grouped = <String, List<String>>{};
    for (final folder in template.folders) {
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
        print('$prefix${CliColors.cyan(key)}/');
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
          print('$subPrefix$subMarker${CliColors.cyan(subFolder)}/');
        }
      }
    }

    print('');
    print(CliColors.dim('Example output: lib/features/authentication/'));
    if (hasPlaceholder) {
      print(CliColors.dim(
          'Note: {STATE_MANAGEMENT} will be replaced with your chosen state management folder'));
    }
  }

  /// Colorize a file path
  String _colorizePath(String path) {
    final parts = p.split(path);
    final coloredParts = parts.map((segment) {
      final lower = segment.toLowerCase();
      if (lower == 'features' ||
          lower == 'data' ||
          lower == 'presentation' ||
          lower == 'domain') {
        return CliColors.green(segment);
      } else {
        return CliColors.reset(segment);
      }
    }).toList();

    return coloredParts.join(p.separator);
  }
}
