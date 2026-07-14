import 'dart:io';

import '../application/config_service.dart';
import '../application/create_feature_service.dart';
import '../application/delete_template_service.dart';
import '../application/list_state_management_service.dart';
import '../application/list_templates_service.dart';
import '../application/save_template_service.dart';
import '../domain/repositories/i_file_system.dart';
import '../domain/repositories/i_template_repository.dart';
import '../domain/repositories/i_user_input.dart';
import '../infrastructure/json_config_repository.dart';
import '../version.dart';
import 'commands/base_command.dart';
import 'commands/config_command.dart';
import 'commands/create_command.dart';
import 'commands/delete_template_command.dart';
import 'commands/help_command.dart';
import 'commands/list_state_management_command.dart';
import 'commands/list_templates_command.dart';
import 'commands/save_template_command.dart';
import 'commands/show_template_command.dart';
import 'printer.dart';

/// Main command runner for the CLI
class CommandRunner {
  final IUserInput userInput;
  final ITemplateRepository templateRepository;
  final IFileSystem fileSystem;
  final CliPrinter printer;
  final ConfigService configService;

  CommandRunner({
    required this.userInput,
    required this.templateRepository,
    required this.fileSystem,
    required this.printer,
  }) : configService = ConfigService(
          repository: JsonConfigRepository(),
        );

  /// Run a command based on arguments
  Future<void> run(List<String> args) async {
    if (args.isEmpty) {
      printer.printHelp();
      exit(1);
    }

    final commandName = args[0];

    // Version is handled before command dispatch so it works with no config.
    if (commandName == 'version' ||
        commandName == '--version' ||
        commandName == '-v') {
      print('feature_maker $packageVersion');
      return;
    }

    try {
      final command = _createCommand(commandName);

      if (command == null) {
        printer.error('Unknown command: $commandName');
        printer.printHelp();
        exit(1);
      }

      // Parse arguments for the command
      if (args.length > 1) {
        final commandArgs = args.sublist(1);
        try {
          command.argResults = command.argParser.parse(commandArgs);
        } catch (e) {
          printer.error('Invalid arguments: $e');
          command.printUsage();
          exit(1);
        }
      } else {
        // Parse empty args to handle defaults/flags if any
        command.argResults = command.argParser.parse([]);
      }

      await command.execute();

      // A command may handle its own error and return; still exit non-zero so
      // scripts and CI can detect the failure.
      if (printer.hadError) {
        exit(1);
      }
    } catch (e) {
      printer.error('Error: $e');
      exit(1);
    }
  }

  BaseCommand? _createCommand(String commandName) {
    switch (commandName) {
      case 'create':
        return CreateCommand(
          printer: printer,
          userInput: userInput,
          templatesService:
              ListTemplatesService(repository: templateRepository),
          stateManagementService: ListStateManagementService(),
          createFeatureService: CreateFeatureService(fileSystem: fileSystem),
          configService: configService,
        );

      case 'config':
        return ConfigCommand(
          printer: printer,
          configService: configService,
        );

      case 'save-template':
        return SaveTemplateCommand(
          printer: printer,
          userInput: userInput,
          saveTemplateService: SaveTemplateService(
            repository: templateRepository,
            fileSystem: fileSystem,
          ),
        );

      case 'list-templates':
        return ListTemplatesCommand(
          printer: printer,
          templatesService:
              ListTemplatesService(repository: templateRepository),
        );

      case 'show-template':
        return ShowTemplateCommand(
          printer: printer,
          userInput: userInput,
          templatesService:
              ListTemplatesService(repository: templateRepository),
        );

      case 'delete-template':
        return DeleteTemplateCommand(
          printer: printer,
          userInput: userInput,
          deleteTemplateService:
              DeleteTemplateService(repository: templateRepository),
        );

      case 'list-state-management':
        return ListStateManagementCommand(
          printer: printer,
          stateManagementService: ListStateManagementService(),
        );

      case 'help':
      case '--help':
      case '-h':
        return HelpCommand(printer: printer);

      default:
        return null;
    }
  }
}
