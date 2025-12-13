import '../../application/config_service.dart';
import '../../domain/entities/storage_scope.dart';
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

    // Removed global support as requested
    /*
    argParser.addFlag(
      'global',
      abbr: 'g',
      help: 'Apply to global configuration (user home)',
      negatable: false,
    );
    */

    /*
    argParser.addFlag(
      'local',
      abbr: 'l',
      help: 'Apply to local configuration (project)',
      negatable: false,
    );
    */
  }

  @override
  String get name => 'config';

  @override
  String get description => 'Manage tool configuration';

  @override
  Future<void> execute() async {
    final scope = StorageScope.local; // Force local scope

    // Check flags
    if (argResults?['reset'] == true) {
      await _resetConfig(scope);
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
      await _setPath(setPath, scope);
      return;
    }

    // Default to show if no args
    await _showConfig();
    printUsage();
  }

  // Helper _getScopeFromArgs removed as we force local
  /*
  StorageScope? _getScopeFromArgs() {
    final global = argResults?['global'] as bool? ?? false;
    final local = argResults?['local'] as bool? ?? false;

    if (global && local) {
      printer.error('Cannot specify both --global and --local');
      return null;
    }

    if (global) return StorageScope.global;
    if (local) return StorageScope.local;

    // Default to local for safety, similar to git config
    return StorageScope.local;
  }
  */

  Future<void> _setPath(String path, StorageScope scope) async {
    try {
      await configService.setBasePath(path, scope: scope);
      printer.success('Base path updated to: $path (${scope.name})');
    } catch (e) {
      printer.error('Failed to update config: $e');
    }
  }

  Future<void> _resetConfig(StorageScope scope) async {
    try {
      await configService.resetConfig(scope: scope);
      printer.success('Configuration reset to defaults (${scope.name})');
    } catch (e) {
      printer.error('Failed to reset config: $e');
    }
  }

  Future<void> _showConfig() async {
    final basePath = await configService.getBasePath();

    // Determine source
    // This is a bit simplistic, ideally we'd query scopes specifically to know where it came from
    // But for now showing the resolved path is key.

    printer.success('Configuration:');
    print('  Base Path (Resolved): $basePath');

    // Attempt to check scopes to give more info
    // We can't access check methods on ConfigService that easily via public API without exposing more
    // But we can check if explicit scopes exist via configService.hasConfig
    // Wait configService.hasConfig checks EITHER.
    // Let's just show the resolved path which is what matters.
  }
}
