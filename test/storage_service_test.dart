import 'package:flutter_feature_maker/src/infrastructure/storage_service.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  // Note: resolveGlobalPath builds paths with the host's separator via the
  // `path` package (correct at runtime on each OS). Expectations here use
  // p.join so they stay host-independent — the logic under test is *which*
  // base directory is selected, not the separator style.
  group('StorageService.resolveGlobalPath', () {
    test('Windows uses %APPDATA%', () {
      final path = StorageService.resolveGlobalPath(
        operatingSystem: 'windows',
        environment: {
          'APPDATA': r'C:\Users\me\AppData\Roaming',
          'USERPROFILE': r'C:\Users\me',
        },
        fallbackDirectory: r'C:\tmp',
      );
      expect(path, p.join(r'C:\Users\me\AppData\Roaming', 'feature_maker'));
    });

    test('Windows falls back to %USERPROFILE% when APPDATA is missing', () {
      final path = StorageService.resolveGlobalPath(
        operatingSystem: 'windows',
        environment: {'USERPROFILE': r'C:\Users\me'},
        fallbackDirectory: r'C:\tmp',
      );
      expect(path, p.join(r'C:\Users\me', 'feature_maker'));
    });

    test('macOS uses Application Support', () {
      final path = StorageService.resolveGlobalPath(
        operatingSystem: 'macos',
        environment: {'HOME': '/Users/me'},
        fallbackDirectory: '/tmp',
      );
      expect(
          path,
          p.join(
              '/Users/me', 'Library', 'Application Support', 'feature_maker'));
    });

    test('Linux honours XDG_CONFIG_HOME', () {
      final path = StorageService.resolveGlobalPath(
        operatingSystem: 'linux',
        environment: {'XDG_CONFIG_HOME': '/home/me/.xdg', 'HOME': '/home/me'},
        fallbackDirectory: '/tmp',
      );
      expect(path, p.join('/home/me/.xdg', 'feature_maker'));
    });

    test('Linux falls back to ~/.config when XDG is unset', () {
      final path = StorageService.resolveGlobalPath(
        operatingSystem: 'linux',
        environment: {'HOME': '/home/me'},
        fallbackDirectory: '/tmp',
      );
      expect(path, p.join('/home/me', '.config', 'feature_maker'));
    });

    test('empty env values are ignored, not used as a path', () {
      final path = StorageService.resolveGlobalPath(
        operatingSystem: 'linux',
        environment: {'XDG_CONFIG_HOME': '  ', 'HOME': '/home/me'},
        fallbackDirectory: '/tmp',
      );
      expect(path, p.join('/home/me', '.config', 'feature_maker'));
    });

    test('falls back to a dot-folder when no home vars exist', () {
      final path = StorageService.resolveGlobalPath(
        operatingSystem: 'linux',
        environment: const {},
        fallbackDirectory: '/work/project',
      );
      expect(path, p.join('/work/project', '.feature_maker'));
    });
  });
}
