import '../../application/architecture_advisor.dart';
import '../../application/config_service.dart';
import '../../application/create_feature_service.dart';
import '../../application/list_state_management_service.dart';
import '../../application/list_templates_service.dart';
import '../../domain/entities/feature.dart';
import '../../domain/entities/state_management_option.dart';
import '../../domain/entities/template.dart';
import '../../domain/repositories/i_user_input.dart';
import '../../utils/path_validator.dart';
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
      'name',
      abbr: 'n',
      help: 'Feature name (skips the interactive prompt)',
      valueHelp: 'authentication',
    );
    argParser.addOption(
      'template',
      abbr: 't',
      help: 'Template name or number (skips the interactive prompt)',
      valueHelp: 'Clean',
    );
    argParser.addOption(
      'state',
      abbr: 's',
      help: 'State management name or number (skips the interactive prompt)',
      valueHelp: 'bloc',
    );
    argParser.addOption(
      'path',
      abbr: 'p',
      help: 'Output directory for the feature (overrides config default)',
      valueHelp: 'lib/features',
    );
    argParser.addFlag(
      'force',
      abbr: 'f',
      negatable: false,
      help: 'Overwrite an existing feature of the same name without aborting',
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

      // Resolve template (from --template flag or interactive prompt)
      final template = await _resolveTemplate(allTemplates);
      if (template == null) {
        return;
      }

      // Resolve state management (template's predefined one, --state flag,
      // or interactive prompt)
      final stateManagement = _resolveStateManagement(template);
      if (stateManagement == null) {
        return;
      }

      // Resolve feature name (from --name flag or interactive prompt)
      final featureName = _resolveFeatureName();
      if (featureName == null) {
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

      final force = argResults?['force'] as bool? ?? false;

      // Create feature
      await _createFeature(
        template,
        stateManagement,
        featureName,
        basePath,
        force: force,
      );
    } catch (e) {
      printer.error('Failed to create feature: $e');
    }
  }

  /// Look up a template by 1-based index or by name.
  Future<Template?> _findTemplate(String value) async {
    final index = int.tryParse(value);
    if (index != null) {
      return templatesService.findTemplateByIndex(index);
    }
    return templatesService.findTemplateByName(value);
  }

  /// Resolve the template from the `--template` flag, or prompt for it.
  Future<Template?> _resolveTemplate(List<Template> templates) async {
    final flag = argResults?['template'] as String?;
    if (flag != null && flag.isNotEmpty) {
      final template = await _findTemplate(flag);
      if (template == null) {
        printer.error('Template "$flag" not found');
      }
      return template;
    }
    return _selectTemplate(templates);
  }

  Future<Template?> _selectTemplate(List<Template> templates) async {
    printer.printTemplateSelection(templates);

    final input = userInput.prompt('\n📝 Enter template name (or number): ');

    // Null means end-of-input (e.g. non-interactive / piped stdin exhausted).
    if (input == null || input.isEmpty) {
      printer.error(
        'No template selected. Pass --template <name> for non-interactive use.',
      );
      return null;
    }

    final template = await _findTemplate(input);
    if (template == null) {
      printer.error('Template "$input" not found');
    }
    return template;
  }

  /// Resolve state management: the template's predefined choice, the `--state`
  /// flag, or an interactive prompt.
  StateManagementOption? _resolveStateManagement(Template template) {
    if (template.stateManagement != null) {
      final option =
          stateManagementService.findOption(template.stateManagement!);
      if (option == null) {
        printer.error(
            'Invalid state management in template: ${template.stateManagement}');
        return null;
      }
      print('');
      printer.info("Using template's state management: ${option.name}");
      return option;
    }

    final flag = argResults?['state'] as String?;
    if (flag != null && flag.isNotEmpty) {
      final option = stateManagementService.findOption(flag);
      if (option == null) {
        printer.error('State management "$flag" not found');
      }
      return option;
    }

    return _selectStateManagement();
  }

  StateManagementOption? _selectStateManagement() {
    final options = stateManagementService.getAllOptions();
    printer.printStateManagementSelection(options);

    final input = userInput.prompt(
      '\n📝 Enter state management (name or number): ',
    );

    // Null means end-of-input; abort instead of re-prompting forever.
    if (input == null) {
      printer.error(
        'No state management selected. Pass --state <name> for '
        'non-interactive use.',
      );
      return null;
    }

    final option = stateManagementService.findOption(input);
    if (option == null) {
      printer.error('State management "$input" not found');
      return _selectStateManagement();
    }

    return option;
  }

  /// Resolve the feature name from the `--name` flag, or prompt for it.
  String? _resolveFeatureName() {
    final flag = argResults?['name'] as String?;
    if (flag != null && flag.isNotEmpty) {
      final error = PathValidator.validateFeatureName(flag);
      if (error != null) {
        printer.error(error);
        return null;
      }
      return flag.trim();
    }
    return _getFeatureName();
  }

  String? _getFeatureName() {
    final name = userInput.prompt('\n🎯 Enter feature name: ');

    // Null means end-of-input (e.g. piped stdin exhausted); abort instead of
    // re-prompting to avoid an infinite loop.
    if (name == null) {
      printer.error(
        'No feature name provided. Pass --name <name> for non-interactive use.',
      );
      return null;
    }

    final error = PathValidator.validateFeatureName(name);
    if (error != null) {
      printer.error(error);
      return _getFeatureName();
    }

    return name.trim();
  }

  Future<void> _createFeature(
    Template template,
    StateManagementOption stateManagement,
    String featureName,
    String outputDirectory, {
    bool force = false,
  }) async {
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

    // Abort if the feature already exists, unless --force was passed. Without
    // this the tool silently skips existing folders and reports success,
    // hiding the fact that nothing was (re)generated.
    if (!force &&
        await createFeatureService.featureExists(
          feature,
          outputDirectory: outputDirectory,
        )) {
      printer.error(
        'Feature "$snakeCaseName" already exists at '
        '${createFeatureService.featureRootPath(feature, outputDirectory: outputDirectory)}.\n'
        '   Re-run with --force to add missing folders/files.',
      );
      return;
    }

    // Surface a non-blocking advisory when the template + state-management
    // pairing is a known conceptual mismatch (e.g. BLoC inside MVC controllers).
    final advisory =
        ArchitectureAdvisor.advise(template.name, stateManagement.name);
    if (advisory != null) {
      printer.warning(advisory);
    }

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
