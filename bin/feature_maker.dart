#!/usr/bin/env dart

import 'package:flutter_feature_maker/src/cli/command_runner.dart';
import 'package:flutter_feature_maker/src/cli/printer.dart';
import 'package:flutter_feature_maker/src/infrastructure/file_system_impl.dart';
import 'package:flutter_feature_maker/src/infrastructure/json_template_repository.dart';
import 'package:flutter_feature_maker/src/infrastructure/terminal_input_impl.dart';

/// Main entry point for the Flutter Feature Maker CLI
void main(List<String> args) async {
  // Initialize dependencies
  final userInput = TerminalInputImpl();
  final templateRepository = JsonTemplateRepository();
  final fileSystem = FileSystemImpl();
  final printer = CliPrinter();

  // Create and run command runner
  final runner = CommandRunner(
    userInput: userInput,
    templateRepository: templateRepository,
    fileSystem: fileSystem,
    printer: printer,
  );

  await runner.run(args);
}
