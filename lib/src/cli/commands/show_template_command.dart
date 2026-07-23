import '../../application/list_templates_service.dart';
import '../../domain/repositories/i_user_input.dart';
import '../colors.dart';
import 'base_command.dart';

/// Command to show detailed template information
class ShowTemplateCommand extends BaseCommand {
  final IUserInput userInput;
  final ListTemplatesService templatesService;

  ShowTemplateCommand({
    required super.printer,
    required this.userInput,
    required this.templatesService,
  });

  @override
  Future<void> execute() async {
    try {
      // Get all templates
      final allTemplates = await templatesService.getAllTemplates();

      if (allTemplates.isEmpty) {
        printer.warning('No templates found');
        return;
      }

      // Show available templates
      print('');
      print(CliColors.yellow('📖 Show Template Details'));
      print('');
      printer.printTemplateSelection(allTemplates);

      // Get template selection
      print('');
      final input = userInput.prompt(
        CliColors.yellow('📝 Enter template name or number: '),
      );

      if (input == null || input.isEmpty) {
        printer.info('Cancelled');
        return;
      }

      // Find template by name or number
      final templateNumber = int.tryParse(input);
      final template = templateNumber != null
          ? await templatesService.findTemplateByIndex(templateNumber)
          : await templatesService.findTemplateByName(input);

      if (template == null) {
        printer.error('Template not found: $input');
        return;
      }

      // Show detailed template information
      print('');
      printer.printTemplateDetails(template);
    } catch (e) {
      printer.error('Failed to show template: $e');
    }
  }
}
