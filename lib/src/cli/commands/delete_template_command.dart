import '../../application/delete_template_service.dart';
import '../../domain/entities/storage_scope.dart';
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
  }) {
    argParser.addFlag(
      'global',
      abbr: 'g',
      help: 'Delete from global storage (user home)',
      negatable: false,
    );

    argParser.addFlag(
      'local',
      abbr: 'l',
      help: 'Delete from local storage (project)',
      negatable: false,
    );
  }

  String get name => 'delete-template';

  String get description => 'Delete a custom template';

  @override
  Future<void> execute() async {
    try {
      final scope = _getScopeFromArgs();
      // If scope is null (both flags set), error printed by helper, but we need to return
      // Wait helper is valid? _getScopeFromArgs prints error? Yes logic copied from others.
      if (argResults?['global'] == true && argResults?['local'] == true) {
        return; // Helper logic inline for now or copy it
      }

      // getCustomTemplates returns merged list always.
      // If we want to show only from scope, we'd need to update service.
      // But usually "list all available to delete" is fine, then validation checks scope.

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
        final sourceTag = template.source == StorageScope.global
            ? ' (Global)'
            : template.source == StorageScope.local
                ? ' (Local)'
                : '';
        print(
            '   ${i + 1}. ${CliColors.green(template.name)}${CliColors.dim(sourceTag)} (${template.folders.length} folders)');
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
      StorageScope? templateSource;
      final templateNumber = int.tryParse(input);

      if (templateNumber != null) {
        final template = await deleteTemplateService
            .findCustomTemplateByIndex(templateNumber);
        if (template == null) {
          printer.error('Invalid template number: $templateNumber');
          return;
        }
        templateName = template.name;
        templateSource = template.source;
      } else {
        final template =
            await deleteTemplateService.findCustomTemplateByName(input);
        if (template == null) {
          printer.error('Template not found: $input');
          return;
        }
        templateName = template.name;
        templateSource = template.source;
      }

      // If scope flag is NOT provided, suggest using the source of the selected template?
      // Or just pass null to let repository handle cascading delete (which effectively matches finding by name)
      // Actually, if I select a Global template but run with --local, validation should fail.

      // If flags set, use flags. If not, use the source of the resolved template (safest).
      // However, if I resolved a Global template, and pass --local, scope is Local.
      // validateDeletion should fail.

      // Use explicit scope if provided, else resolved source

      // Validate deletion
      final validationError = await deleteTemplateService
          .validateDeletion(templateName, scope: scope);
      // Note: if scope is null, repository checks existence in ANY (cascading).
      // If I resolved the template, it exists.
      // BUT, if I resolved a "Global" template, and I pass --local, scope is Local.
      // Repository.templateExists(name, scope: Local) -> false.
      // Validation fails. Good.

      if (validationError != null) {
        printer.error(validationError);
        return;
      }

      // Confirm deletion
      print('');
      final scopeMsg = scope == null
          ? (templateSource == StorageScope.global ? 'Global' : 'Local')
          : (scope == StorageScope.global ? 'Global' : 'Local');

      final shouldDelete = userInput.confirm(
        CliColors.yellow(
            '⚠️  Are you sure you want to delete "$templateName" from $scopeMsg? (y/n): '),
      );

      if (!shouldDelete) {
        printer.info('Deletion cancelled');
        return;
      }

      // Delete template
      await deleteTemplateService.deleteTemplate(templateName, scope: scope);
      print('');
      printer.success('Template "$templateName" deleted successfully!');
    } catch (e) {
      printer.error('Failed to delete template: $e');
    }
  }

  StorageScope? _getScopeFromArgs() {
    final global = argResults?['global'] as bool? ?? false;
    final local = argResults?['local'] as bool? ?? false;

    if (global && local) {
      printer.error('Cannot specify both --global and --local');
      // We should arguably return null here but caller can't distinguish.
      // But checking flags usually happens before execution logic if we want to be strict.
      // The logic in loop above does manual check.
      return null;
    }

    if (global) return StorageScope.global;
    if (local) return StorageScope.local;

    return null; // Both false, implying default/cascading
  }
}
