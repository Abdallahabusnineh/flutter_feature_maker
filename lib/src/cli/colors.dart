/// ANSI color codes for terminal output
class CliColors {
  // Reset
  static String reset(String text) => '\x1B[0m$text\x1B[0m';

  // Regular colors
  static String green(String text) => '\x1B[32m$text\x1B[0m';
  static String yellow(String text) => '\x1B[33m$text\x1B[0m';
  static String red(String text) => '\x1B[31m$text\x1B[0m';
  static String blue(String text) => '\x1B[34m$text\x1B[0m';
  static String cyan(String text) => '\x1B[36m$text\x1B[0m';
  static String magenta(String text) => '\x1B[35m$text\x1B[0m';

  // Bold colors
  static String boldGreen(String text) => '\x1B[1;32m$text\x1B[0m';
  static String boldYellow(String text) => '\x1B[1;33m$text\x1B[0m';
  static String boldRed(String text) => '\x1B[1;31m$text\x1B[0m';
  static String boldBlue(String text) => '\x1B[1;34m$text\x1B[0m';
  static String boldCyan(String text) => '\x1B[1;36m$text\x1B[0m';

  // Dim
  static String dim(String text) => '\x1B[2m$text\x1B[0m';
}
