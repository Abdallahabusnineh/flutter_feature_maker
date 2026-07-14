import 'dart:io';

import 'package:flutter_feature_maker/src/domain/entities/storage_scope.dart';
import 'package:flutter_feature_maker/src/domain/entities/template.dart';
import 'package:flutter_feature_maker/src/infrastructure/json_template_repository.dart';
import 'package:flutter_feature_maker/src/infrastructure/storage_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory globalDir;
  late Directory localDir;
  late JsonTemplateRepository repo;

  setUp(() {
    globalDir = Directory.systemTemp.createTempSync('ffm_global_');
    localDir = Directory.systemTemp.createTempSync('ffm_local_');
    repo = JsonTemplateRepository(
      storageService: StorageService(
        globalPathOverride: globalDir.path,
        localPathOverride: localDir.path,
      ),
    );
  });

  tearDown(() {
    if (globalDir.existsSync()) globalDir.deleteSync(recursive: true);
    if (localDir.existsSync()) localDir.deleteSync(recursive: true);
  });

  Template custom(String name, {StorageScope? source}) => Template(
        name: name,
        folders: const ['data/models', 'presentation/{STATE_MANAGEMENT}'],
        isBuiltIn: false,
        source: source,
      );

  test('built-in templates are always available', () {
    final names = repo.getBuiltInTemplates().map((t) => t.name).toSet();
    expect(names, containsAll(['Clean', 'MVC', 'MVVM', 'CLEAN_SIMPLE']));
  });

  test('save then load a local template round-trips', () async {
    await repo.saveTemplate(custom('MyTemplate'), scope: StorageScope.local);

    final loaded = await repo.loadCustomTemplates(scope: StorageScope.local);
    expect(loaded.keys, ['MyTemplate']);
    expect(loaded['MyTemplate']!.folders,
        ['data/models', 'presentation/{STATE_MANAGEMENT}']);
  });

  test('local template overrides a global template of the same name', () async {
    await repo.saveTemplate(
      Template(name: 'Shared', folders: const ['global/only']),
      scope: StorageScope.global,
    );
    await repo.saveTemplate(
      Template(name: 'Shared', folders: const ['local/only']),
      scope: StorageScope.local,
    );

    final merged = await repo.loadCustomTemplates();
    expect(merged['Shared']!.folders, ['local/only']);
  });

  test('reads the legacy list-only JSON format', () async {
    // Old format stored the folder list directly instead of a map.
    final file = File(p.join(localDir.path, '.feature_maker_templates.json'));
    file.writeAsStringSync('{"Legacy": ["a/b", "c/d"]}');

    final loaded = await repo.loadCustomTemplates(scope: StorageScope.local);
    expect(loaded['Legacy']!.folders, ['a/b', 'c/d']);
  });

  test('deleting a built-in template throws', () {
    expect(
      () => repo.deleteTemplate('Clean'),
      throwsA(isA<Exception>()),
    );
  });

  test('delete removes a custom template', () async {
    await repo.saveTemplate(custom('Temp'), scope: StorageScope.local);
    await repo.deleteTemplate('Temp', scope: StorageScope.local);

    final loaded = await repo.loadCustomTemplates(scope: StorageScope.local);
    expect(loaded, isEmpty);
  });

  test('a corrupt templates file surfaces a FormatException', () async {
    final file = File(p.join(localDir.path, '.feature_maker_templates.json'));
    file.writeAsStringSync('{ this is not valid json ');

    expect(
      () => repo.loadCustomTemplates(scope: StorageScope.local),
      throwsA(isA<FormatException>()),
    );
  });

  test('templateExists is true for built-ins and saved customs', () async {
    expect(await repo.templateExists('MVC'), isTrue);
    expect(await repo.templateExists('Nope'), isFalse);

    await repo.saveTemplate(custom('Saved'), scope: StorageScope.local);
    expect(await repo.templateExists('Saved'), isTrue);
  });
}
