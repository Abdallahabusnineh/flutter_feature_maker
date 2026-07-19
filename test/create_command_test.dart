import 'dart:io';

import 'package:flutter_feature_maker/src/application/config_service.dart';
import 'package:flutter_feature_maker/src/application/create_feature_service.dart';
import 'package:flutter_feature_maker/src/application/list_state_management_service.dart';
import 'package:flutter_feature_maker/src/application/list_templates_service.dart';
import 'package:flutter_feature_maker/src/cli/commands/create_command.dart';
import 'package:flutter_feature_maker/src/cli/printer.dart';
import 'package:flutter_feature_maker/src/infrastructure/json_config_repository.dart';
import 'package:flutter_feature_maker/src/infrastructure/json_template_repository.dart';
import 'package:flutter_feature_maker/src/infrastructure/storage_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/fake_user_input.dart';
import 'support/in_memory_file_system.dart';

void main() {
  late Directory storageDir;
  late InMemoryFileSystem fs;
  late CliPrinter printer;

  setUp(() {
    storageDir = Directory.systemTemp.createTempSync('ffm_cmd_');
    fs = InMemoryFileSystem();
    printer = CliPrinter();
  });

  tearDown(() {
    if (storageDir.existsSync()) storageDir.deleteSync(recursive: true);
  });

  /// Builds a CreateCommand whose template/config storage is isolated to a temp
  /// dir and whose feature files land in the in-memory file system.
  CreateCommand buildCommand(FakeUserInput input) {
    final storage = StorageService(
      globalPathOverride: p.join(storageDir.path, 'global'),
      localPathOverride: p.join(storageDir.path, 'local'),
    );
    return CreateCommand(
      printer: printer,
      userInput: input,
      templatesService: ListTemplatesService(
        repository: JsonTemplateRepository(storageService: storage),
      ),
      stateManagementService: ListStateManagementService(),
      createFeatureService: CreateFeatureService(fileSystem: fs),
      configService: ConfigService(
        repository: JsonConfigRepository(storageService: storage),
      ),
    );
  }

  Future<void> run(CreateCommand command, List<String> args) async {
    command.argResults = command.argParser.parse(args);
    await command.execute();
  }

  List<String> filesUnder(String featureName) {
    final root = p.join('out', featureName);
    return fs.files.map((f) => p.relative(f, from: root)).toList()..sort();
  }

  group('flag-driven (non-interactive)', () {
    test('creates a feature with no prompts', () async {
      final command = buildCommand(FakeUserInput([]));
      await run(command, [
        '--name',
        'auth',
        '--template',
        'Clean',
        '--state',
        'bloc',
        '--path',
        'out',
      ]);

      expect(printer.hadError, isFalse);
      expect(filesUnder('auth'), contains('presentation/bloc/auth_bloc.dart'));
      expect(filesUnder('auth'),
          contains('presentation/screens/auth_screen.dart'));
    });

    test('unknown template flag reports an error and writes nothing', () async {
      final command = buildCommand(FakeUserInput([]));
      await run(command, [
        '--name',
        'auth',
        '--template',
        'DoesNotExist',
        '--state',
        'bloc',
        '--path',
        'out',
      ]);

      expect(printer.hadError, isTrue);
      expect(fs.files, isEmpty);
    });

    test('invalid feature name flag reports an error', () async {
      final command = buildCommand(FakeUserInput([]));
      await run(command, [
        '--name',
        'bad/name',
        '--template',
        'Clean',
        '--state',
        'bloc',
        '--path',
        'out',
      ]);

      expect(printer.hadError, isTrue);
      expect(fs.files, isEmpty);
    });

    test('existing feature aborts without --force, succeeds with it', () async {
      await run(buildCommand(FakeUserInput([])), [
        '--name',
        'dup',
        '--template',
        'MVC',
        '--state',
        'bloc',
        '--path',
        'out'
      ]);
      expect(printer.hadError, isFalse);

      // Second run without --force: error.
      final printer2 = CliPrinter();
      printer = printer2;
      await run(buildCommand(FakeUserInput([])), [
        '--name',
        'dup',
        '--template',
        'MVC',
        '--state',
        'bloc',
        '--path',
        'out'
      ]);
      expect(printer2.hadError, isTrue);

      // Third run with --force: no error.
      final printer3 = CliPrinter();
      printer = printer3;
      await run(buildCommand(FakeUserInput([])), [
        '--name',
        'dup',
        '--template',
        'MVC',
        '--state',
        'bloc',
        '--path',
        'out',
        '--force',
      ]);
      expect(printer3.hadError, isFalse);
    });
  });

  group('interactive prompts', () {
    test('reads template, state and name from input', () async {
      final command =
          buildCommand(FakeUserInput(['Clean', 'cubit', 'profile']));
      await run(command, ['--path', 'out']);

      expect(printer.hadError, isFalse);
      expect(filesUnder('profile'),
          contains('presentation/cubit/profile_cubit.dart'));
    });

    test('aborts cleanly when input ends before a name is given', () async {
      // Template + state answered, but stdin exhausted at the name prompt.
      final command = buildCommand(FakeUserInput(['Clean', 'bloc']));
      await run(command, ['--path', 'out']);

      expect(printer.hadError, isTrue);
      expect(fs.files, isEmpty);
    });
  });
}
