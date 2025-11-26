import '../../application/delete_template_service.dart';
import '../../domain/repositories/i_user_input.dart';
import '../colors.dart';
import 'base_command.dart';

/// Command to delete a custom template
class DeleteTemplateCommand extends BaseCommand {
  final IUserInput userInput;
  final DeleteTemplateService deleteTemplateService;

  DeleteTemplateCommand({
    required super.printer,
    required this.userInput,
    required this.deleteTemplateService,
  });

  @override
  Future<void> execute() async {
    try {
      // Get custom templates
      final customTemplates = await deleteTemplateService.getCustomTemplates();

      if (customTemplates.isEmpty) {
        printer.warning('No custom templates found to delete');
        print(CliColors.dim('   Built-in templates cannot be deleted'));
        return;
      }

      // Show available templates
      print('');
      print(CliColors.yellow('🗑️  Delete Custom Template'));
      print('');
      print(CliColors.yellow('Available custom templates:'));
      for (var i = 0; i < customTemplates.length; i++) {
        final template = customTemplates[i];
        print(
            '   ${i + 1}. ${CliColors.green(template.name)} (${template.folders.length} folders)');
      }

      // Get template selection
      print('');
      final input = userInput.prompt(
        CliColors.yellow('📝 Enter template name or number to delete: '),
      );

      if (input == null || input.isEmpty) {
        printer.info('Cancelled');
        return;
      }

      // Find template by name or number
      String? templateName;
      final templateNumber = int.tryParse(input);

      if (templateNumber != null) {
        final template = await deleteTemplateService
            .findCustomTemplateByIndex(templateNumber);
        if (template == null) {
          printer.error('Invalid template number: $templateNumber');
          return;
        }
        templateName = template.name;
      } else {
        final template =
            await deleteTemplateService.findCustomTemplateByName(input);
        if (template == null) {
          printer.error('Template not found: $input');
          return;
        }
        templateName = template.name;
      }

      // Validate deletion
      final validationError =
          await deleteTemplateService.validateDeletion(templateName);
      if (validationError != null) {
        printer.error(validationError);
        return;
      }

      // Confirm deletion
      print('');
      final shouldDelete = userInput.confirm(
        CliColors.yellow(
            '⚠️  Are you sure you want to delete "$templateName"? (y/n): '),
      );

      if (!shouldDelete) {
        printer.info('Deletion cancelled');
        return;
      }

      // Delete template
      await deleteTemplateService.deleteTemplate(templateName);
      print('');
      printer.success('Template "$templateName" deleted successfully!');
    } catch (e) {
      printer.error('Failed to delete template: $e');
    }
  }
}
