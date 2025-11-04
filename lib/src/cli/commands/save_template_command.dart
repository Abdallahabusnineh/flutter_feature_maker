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
          CliColors.yellow('⚠️  Template "$name" already exists. Overwrite? (y/n): '),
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
    print(CliColors.yellow('📁 Enter folder paths (relative, press Enter twice to finish):'));
    print(CliColors.yellow('Examples: data/models, presentation/screens, {STATE_MANAGEMENT}'));
    print(CliColors.yellow('Tip: Use {STATE_MANAGEMENT} as placeholder for dynamic state management folder'));

    final folders = userInput.readMultipleLines('');

    if (folders.isEmpty) {
      printer.error('At least one folder path is required');
      return null;
    }

    return folders;
  }
}

