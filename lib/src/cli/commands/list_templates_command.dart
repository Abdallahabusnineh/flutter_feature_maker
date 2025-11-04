import '../../application/list_templates_service.dart';
import 'base_command.dart';

/// Command to list all templates
class ListTemplatesCommand extends BaseCommand {
  final ListTemplatesService templatesService;

  ListTemplatesCommand({
    required super.printer,
    required this.templatesService,
  });

  @override
  Future<void> execute() async {
    try {
      final builtIn = templatesService.getBuiltInTemplates();
      final custom = await templatesService.getCustomTemplates();

      printer.printTemplates(builtIn, custom);
    } catch (e) {
      printer.error('Failed to list templates: $e');
    }
  }
}

