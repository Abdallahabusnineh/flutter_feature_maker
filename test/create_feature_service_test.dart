import 'package:flutter_feature_maker/src/application/create_feature_service.dart';
import 'package:flutter_feature_maker/src/domain/entities/feature.dart';
import 'package:flutter_feature_maker/src/domain/entities/state_management_option.dart';
import 'package:flutter_feature_maker/src/domain/entities/template.dart';
import 'package:flutter_feature_maker/src/infrastructure/state_management_registry.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/in_memory_file_system.dart';

/// Built-in template folder lists, mirrored from JsonTemplateRepository so the
/// generation matrix is exercised without touching disk.
const _templates = <String, List<String>>{
  'Clean': [
    'domain/entities',
    'domain/repositories',
    'domain/usecases',
    'data/datasources',
    'data/models',
    'data/repositories',
    'presentation/{STATE_MANAGEMENT}',
    'presentation/screens',
    'presentation/widgets',
  ],
  'MVC': ['models', 'view', 'controllers'],
  'MVVM': ['models', 'view', 'viewmodels', 'services'],
  'CLEAN_SIMPLE': [
    'data/models',
    'data/datasources',
    'data/repository',
    'presentation/{STATE_MANAGEMENT}',
    'presentation/screens',
    'presentation/widgets',
  ],
};

const _outputDir = 'out';
const _featureName = 'my_feat';

/// Generates [templateName] + [smName] into an in-memory FS and returns the
/// created file paths relative to the feature root.
Future<List<String>> _generate(String templateName, String smName) async {
  final fs = InMemoryFileSystem();
  final service = CreateFeatureService(fileSystem: fs);
  final sm = StateManagementRegistry.findByName(smName)!;

  final template = Template(
    name: templateName,
    folders: _templates[templateName]!,
    isBuiltIn: true,
  );

  final resolvedFolders = service.replacePlaceholder(template.folders, sm);
  final feature = Feature(
    name: _featureName,
    snakeCaseName: _featureName,
    template: template,
    stateManagement: sm,
    resolvedFolders: resolvedFolders,
  );

  await service.createFeatureFolders(feature, outputDirectory: _outputDir);
  await service.createExampleFiles(feature, outputDirectory: _outputDir);

  final root = p.join(_outputDir, _featureName);
  return fs.files.map((f) => p.relative(f, from: root)).toList()..sort();
}

void main() {
  group('replacePlaceholder', () {
    test('expands {STATE_MANAGEMENT} to the folder name', () {
      final service = CreateFeatureService(fileSystem: InMemoryFileSystem());
      const provider = StateManagementOption(
          name: 'provider', folderName: 'providers', description: '');

      final result = service.replacePlaceholder(
        ['presentation/{STATE_MANAGEMENT}', 'data/models'],
        provider,
      );

      expect(result, ['presentation/providers', 'data/models']);
    });
  });

  group('featureExists', () {
    test('is false before creation and true after', () async {
      final fs = InMemoryFileSystem();
      final service = CreateFeatureService(fileSystem: fs);
      final feature = Feature(
        name: _featureName,
        snakeCaseName: _featureName,
        template: const Template(name: 'MVC', folders: ['view']),
        stateManagement: StateManagementRegistry.findByName('bloc')!,
        resolvedFolders: const ['view'],
      );

      expect(
        await service.featureExists(feature, outputDirectory: _outputDir),
        isFalse,
      );
      await service.createFeatureFolders(feature, outputDirectory: _outputDir);
      expect(
        await service.featureExists(feature, outputDirectory: _outputDir),
        isTrue,
      );
    });
  });

  group('Clean template', () {
    test('bloc puts SM files under presentation/<sm> and a screen', () async {
      final files = await _generate('Clean', 'bloc');
      expect(files, contains('presentation/bloc/my_feat_bloc.dart'));
      expect(files, contains('presentation/bloc/my_feat_event.dart'));
      expect(files, contains('presentation/bloc/my_feat_state.dart'));
      expect(files, contains('presentation/screens/my_feat_screen.dart'));
    });

    test('provider resolves to presentation/providers', () async {
      final files = await _generate('Clean', 'provider');
      expect(files, contains('presentation/providers/my_feat_provider.dart'));
    });
  });

  group('MVC template', () {
    test('bloc files go in controllers/, with no stray presentation folder',
        () async {
      final files = await _generate('MVC', 'bloc');
      expect(files, contains('controllers/my_feat_bloc.dart'));
      expect(files, contains('controllers/my_feat_event.dart'));
      expect(files, contains('controllers/my_feat_state.dart'));
      expect(files, contains('view/my_feat_screen.dart'));
      expect(
        files.where((f) => f.startsWith('presentation/')),
        isEmpty,
        reason: 'MVC has no presentation layer; none should be invented',
      );
    });

    test('getx creates a single controller file, no duplicates', () async {
      final files = await _generate('MVC', 'getx');
      expect(files.where((f) => f.contains('_controller.dart')),
          ['controllers/my_feat_controller.dart']);
      expect(files.where((f) => f.startsWith('presentation/')), isEmpty);
    });
  });

  group('MVVM template', () {
    test('bloc files go in viewmodels/, service stub in services/', () async {
      final files = await _generate('MVVM', 'bloc');
      expect(files, contains('viewmodels/my_feat_bloc.dart'));
      expect(files, contains('viewmodels/my_feat_event.dart'));
      expect(files, contains('viewmodels/my_feat_state.dart'));
      expect(files, contains('services/my_feat_service.dart'));
      expect(files, contains('view/my_feat_screen.dart'));
      expect(
        files.where((f) => f.startsWith('presentation/')),
        isEmpty,
        reason: 'MVVM has no presentation layer; none should be invented',
      );
    });

    test('no screen file is generated inside viewmodels', () async {
      final files = await _generate('MVVM', 'cubit');
      expect(
          files.where(
              (f) => f.contains('viewmodels/') && f.endsWith('_screen.dart')),
          isEmpty);
    });
  });

  group('all built-in template x state-management combos', () {
    for (final template in _templates.keys) {
      for (final sm in ['bloc', 'cubit', 'provider', 'riverpod', 'getx']) {
        test(
            '$template + $sm generates a screen and no stray presentation '
            'folder for non-clean templates', () async {
          final files = await _generate(template, sm);
          expect(files.any((f) => f.endsWith('_screen.dart')), isTrue);
          if (template == 'MVC' || template == 'MVVM') {
            expect(files.where((f) => f.startsWith('presentation/')), isEmpty);
          }
        });
      }
    }
  });
}
