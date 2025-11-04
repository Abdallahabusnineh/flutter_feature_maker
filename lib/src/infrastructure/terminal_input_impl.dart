import 'dart:io';

import '../domain/repositories/i_user_input.dart';

/// Concrete implementation for terminal user input
class TerminalInputImpl implements IUserInput {
  @override
  String? readLine() {
    return stdin.readLineSync()?.trim();
  }

  @override
  String? prompt(String message) {
    stdout.write(message);
    return readLine();
  }

  @override
  bool confirm(String message) {
    stdout.write(message);
    final input = readLine()?.toLowerCase();
    return input == 'y' || input == 'yes';
  }

  @override
  List<String> readMultipleLines(String prompt) {
    print(prompt);
    final lines = <String>[];
    int emptyCount = 0;

    while (true) {
      stdout.write('> ');
      final line = readLine();

      if (line == null || line.isEmpty) {
        emptyCount++;
        if (emptyCount >= 1) {
          break;
        }
        continue;
      }

      emptyCount = 0;
      lines.add(line);
    }

    return lines;
  }
}

