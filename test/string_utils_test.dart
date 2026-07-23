import 'package:flutter_feature_maker/src/utils/string_utils.dart';
import 'package:test/test.dart';

void main() {
  group('StringUtils.toSnakeCase', () {
    test('lowercases a single word', () {
      expect(StringUtils.toSnakeCase('Authentication'), 'authentication');
    });

    test('splits camelCase / PascalCase on capitals', () {
      expect(StringUtils.toSnakeCase('UserProfile'), 'user_profile');
      expect(StringUtils.toSnakeCase('myFeature'), 'my_feature');
    });

    test('does not create a leading underscore', () {
      expect(StringUtils.toSnakeCase('User').startsWith('_'), isFalse);
    });
  });

  group('StringUtils.toPascalCase', () {
    test('joins snake_case parts', () {
      expect(StringUtils.toPascalCase('user_profile'), 'UserProfile');
    });

    test('joins space and hyphen separated parts', () {
      expect(StringUtils.toPascalCase('my feature'), 'MyFeature');
      expect(StringUtils.toPascalCase('my-feature'), 'MyFeature');
    });

    test('builds the expected screen class name', () {
      expect(StringUtils.toPascalCase('authentication_screen'),
          'AuthenticationScreen');
    });
  });
}
