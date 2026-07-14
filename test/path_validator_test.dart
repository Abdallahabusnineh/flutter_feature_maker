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
}
