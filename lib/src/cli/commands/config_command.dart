import '../../application/config_service.dart';
import 'base_command.dart';

/// Command to manage configuration
class ConfigCommand extends BaseCommand {
  final ConfigService configService;

  ConfigCommand({
    required super.printer,
    required this.configService,
  }) {
    argParser.addOption(
      'set-path',
      help: 'Set the base path for feature creation',
      valueHelp: 'path/to/features',
    );

    argParser.addFlag(
      'show',
      help: 'Show current configuration',
      negatable: false,
    );

    argParser.addFlag(
      'reset',
      help: 'Reset configuration to defaults',
      negatable: false,
    );
  }

  @override
  String get name => 'config';

  @override
  String get description => 'Manage tool configuration';

  @override
  Future<void> execute() async {
    // Check flags
    if (argResults?['reset'] == true) {
      await _resetConfig();
      return;
    }

    if (argResults?['show'] == true) {
      await _showConfig();
      return;
    }

    final setPath = argResults?['set-path'] as String?;
    if (setPath != null) {
      if (setPath.isEmpty) {
        printer.error('Path cannot be empty');
        return;
      }
      await _setPath(setPath);
      return;
    }

    // Default to show if no args
    await _showConfig();
    printUsage();
  }

  Future<void> _setPath(String path) async {
    try {
      await configService.setBasePath(path);
      printer.success('Base path updated to: $path');
    } catch (e) {
      printer.error('Failed to update config: $e');
    }
  }

  Future<void> _resetConfig() async {
    try {
      await configService.resetConfig();
      printer.success('Configuration reset to defaults');
    } catch (e) {
      printer.error('Failed to reset config: $e');
    }
  }

  Future<void> _showConfig() async {
    final basePath = await configService.getBasePath();
    final isCustom = await configService.hasConfig();

    printer.success('Configuration:');
    print('  Base Path: $basePath ${isCustom ? '(custom)' : '(default)'}');
  }
}
