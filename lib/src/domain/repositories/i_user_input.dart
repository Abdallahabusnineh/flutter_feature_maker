/// Interface for user input operations
abstract class IUserInput {
  /// Read a line of input from the user
  String? readLine();

  /// Prompt the user with a message and read input
  String? prompt(String message);

  /// Ask for confirmation (y/n)
  bool confirm(String message);

  /// Read multiple lines until empty line
  List<String> readMultipleLines(String prompt);
}

