import 'package:flutter_feature_maker/src/utils/path_validator.dart';
import 'package:test/test.dart';

void main() {
  group('PathValidator.validateFeatureName', () {
    test('accepts normal names', () {
      expect(PathValidator.validateFeatureName('authentication'), isNull);
      expect(PathValidator.validateFeatureName('User Profile'), isNull);
      expect(PathValidator.validateFeatureName('my-feature_2'), isNull);
    });

    test('rejects empty / whitespace-only names', () {
      expect(PathValidator.validateFeatureName(''), isNotNull);
      expect(PathValidator.validateFeatureName('   '), isNotNull);
    });

    test('rejects invalid characters', () {
      expect(PathValidator.validateFeatureName('auth/login'), isNotNull);
      expect(PathValidator.validateFeatureName('a@b'), isNotNull);
    });

    test('rejects names with no alphanumeric characters', () {
      // Would snake_case to an empty folder name.
      expect(PathValidator.validateFeatureName('___'), isNotNull);
      expect(PathValidator.validateFeatureName('- -'), isNotNull);
    });
  });

  group('PathValidator.validatePath', () {
    test('accepts a relative path', () {
      expect(PathValidator.validatePath('data/models'), isNull);
    });

    test('rejects absolute, trailing-slash and double-slash paths', () {
      expect(PathValidator.validatePath('/data/models'), isNotNull);
      expect(PathValidator.validatePath('data/models/'), isNotNull);
      expect(PathValidator.validatePath('data//models'), isNotNull);
    });
  });

  group('PathValidator.normalizeTemplateFolder', () {
    test('leaves an already-relative path untouched', () {
      expect(
          PathValidator.normalizeTemplateFolder('data/models'), 'data/models');
      expect(
          PathValidator.normalizeTemplateFolder(
              'presentation/{STATE_MANAGEMENT}'),
          'presentation/{STATE_MANAGEMENT}');
    });

    test('strips lib/features/<name>/ prefix from pasted full paths', () {
      expect(
          PathValidator.normalizeTemplateFolder(
              'lib/features/user/data/models'),
          'data/models');
      expect(
          PathValidator.normalizeTemplateFolder(
              'lib/features/user/presentation/{STATE_MANAGEMENT}'),
          'presentation/{STATE_MANAGEMENT}');
    });

    test('strips features/<name>/ prefix without a leading lib/', () {
      expect(
          PathValidator.normalizeTemplateFolder(
              'features/auth/domain/entities'),
          'domain/entities');
    });

    test('trims whitespace, leading/trailing and double slashes', () {
      expect(PathValidator.normalizeTemplateFolder('  data/models  '),
          'data/models');
      expect(PathValidator.normalizeTemplateFolder('/data/models/'),
          'data/models');
      expect(
          PathValidator.normalizeTemplateFolder('data//models'), 'data/models');
    });

    test('reduces the feature root itself to empty', () {
      expect(PathValidator.normalizeTemplateFolder('lib/features/user'), '');
    });

    test('normalizeTemplateFolders drops entries that reduce to empty', () {
      final result = PathValidator.normalizeTemplateFolders([
        'lib/features/user/data/models',
        'lib/features/user', // feature root -> dropped
        'domain/entities',
      ]);
      expect(result, ['data/models', 'domain/entities']);
    });
  });
}
