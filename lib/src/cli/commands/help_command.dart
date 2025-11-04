import 'base_command.dart';

/// Command to display help information
class HelpCommand extends BaseCommand {
  HelpCommand({required super.printer});

  @override
  Future<void> execute() async {
    printer.printHelp();
  }
}

