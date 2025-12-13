import 'package:args/args.dart';

import '../printer.dart';

/// Base class for all CLI commands
abstract class BaseCommand {
  final CliPrinter printer;
  final ArgParser argParser = ArgParser();
  ArgResults? argResults;

  BaseCommand({required this.printer});

  /// Execute the command
  Future<void> execute();

  /// Print usage information
  void printUsage() {
    print('Usage:');
    print(argParser.usage);
  }
}
