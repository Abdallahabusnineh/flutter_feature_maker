import '../printer.dart';

/// Base class for all CLI commands
abstract class BaseCommand {
  final CliPrinter printer;

  BaseCommand({required this.printer});

  /// Execute the command
  Future<void> execute();
}
