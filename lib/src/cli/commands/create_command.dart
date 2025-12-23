import '../../application/config_service.dart';
import '../../application/create_feature_service.dart';
import '../../application/list_state_management_service.dart';
import '../../application/list_templates_service.dart';
import '../../domain/entities/feature.dart';
import '../../domain/entities/state_management_option.dart';
import '../../domain/entities/template.dart';
import '../../domain/repositories/i_user_input.dart';
import '../../utils/string_utils.dart';
import 'base_command.dart';

/// Command to create a new feature
class CreateCommand extends BaseCommand {
  final IUserInput userInput;
  final ListTemplatesService templatesService;
  final ListStateManagementService stateManagementService;
  final CreateFeatureService createFeatureService;
  final ConfigService configService;

  CreateCommand({
    required super.printer,
    required this.userInput,
    required this.templatesService,
    required this.stateManagementService,
    required this.createFeatureService,
    required this.configService,
  }) {
    argParser.addOption(
      'path',
      abbr: 'p',
      help: 'Output directory for the feature (overrides config default)',
      valueHelp: 'lib/features',
    );
  }

  @override
  Future<void> execute() async {
    try {
      // Get all templates
      final allTemplates = await templatesService.getAllTemplates();

      if (allTemplates.isEmpty) {
        printer.error(
          'No templates found. Create one first using: feature_maker save-template',
        );
        return;
      }

      // Select template
      final template = await _selectTemplate(allTemplates);
      if (template == null) {
        printer.error('Template not found');
        return;
      }

      // Select state management (or use template's predefined one)
      StateManagementOption? stateManagement;

      if (template.stateManagement != null) {
        // Template has a predefined state management, use it
        stateManagement =
            stateManagementService.findOption(template.stateManagement!);
        if (stateManagement == null) {
          printer.error(
              'Invalid state management in template: ${template.stateManagement}');
          return;
        }
        print('');
        printer.info(
            'Using template\'s state management: ${stateManagement.name}');
      } else {
        // Template doesn't have predefined state management, ask user
        stateManagement = _selectStateManagement();
        if (stateManagement == null) {
          printer.error('Invalid state management selection');
          return;
        }
      }

      // Get feature name
      final featureName = _getFeatureName();
      if (featureName == null) {
        printer.error('Feature name cannot be empty');
        return;
      }

      // Determine output directory
      // Priority: CLI > Config > Default
      String basePath;
      final argPath = argResults?['path'] as String?;

      if (argPath != null && argPath.isNotEmpty) {
        basePath = argPath;
      } else {
        basePath = await configService.getBasePath();
      }

      // Create feature
      await _createFeature(template, stateManagement, featureName, basePath);
    } catch (e) {
      printer.error('Failed to create feature: $e');
    }
  }

  Future<Template?> _selectTemplate(List<Template> templates) async {
    printer.printTemplateSelection(templates);

    final input = userInput.prompt('\n📝 Enter template name (or number): ');

    if (input == null || input.isEmpty) {
      return null;
    }

    // Try to parse as index
    final index = int.tryParse(input);
    if (index != null) {
      return templatesService.findTemplateByIndex(index);
    }

    // Find by name
    return templatesService.findTemplateByName(input);
  }

  StateManagementOption? _selectStateManagement() {
    final options = stateManagementService.getAllOptions();
    printer.printStateManagementSelection(options);

    final input = userInput.prompt(
      '\n📝 Enter state management (name or number): ',
    );

    if (input == null || input.isEmpty) {
      printer.error('State management cannot be empty');
      return _selectStateManagement();
    }

    final option = stateManagementService.findOption(input);

    if (option == null) {
      printer.error('State management "$input" not found');
      return _selectStateManagement();
    }

    return option;
  }

  String? _getFeatureName() {
    final name = userInput.prompt('\n🎯 Enter feature name: ');

    if (name == null || name.isEmpty) {
      return null;
    }

    return name;
  }

  Future<void> _createFeature(
    Template template,
    StateManagementOption stateManagement,
    String featureName,
    String outputDirectory,
  ) async {
    final snakeCaseName = StringUtils.toSnakeCase(featureName);

    // Replace state management placeholder
    final resolvedFolders = createFeatureService.replacePlaceholder(
      template.folders,
      stateManagement,
    );

    // Create feature entity
    final feature = Feature(
      name: featureName,
      snakeCaseName: snakeCaseName,
      template: template,
      stateManagement: stateManagement,
      resolvedFolders: resolvedFolders,
    );

    // Create folders
    final createdPaths = await createFeatureService.createFeatureFolders(
      feature,
      outputDirectory: outputDirectory,
    );
    for (final path in createdPaths) {
      printer.pathCreated(path);
    }

    // Create example files
    await createFeatureService.createExampleFiles(
      feature,
      outputDirectory: outputDirectory,
    );

    // Print completion message
    printer.printFeatureComplete(snakeCaseName, stateManagement.name);
  }
}
