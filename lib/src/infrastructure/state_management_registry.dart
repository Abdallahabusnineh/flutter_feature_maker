import '../domain/entities/state_management_option.dart';

/// Registry of available state management options
class StateManagementRegistry {
  static const List<StateManagementOption> _options = [
    StateManagementOption(
      name: 'bloc',
      folderName: 'bloc',
      description: 'BLoC pattern',
    ),
    StateManagementOption(
      name: 'cubit',
      folderName: 'cubit',
      description: 'Cubit (simplified BLoC)',
    ),
    StateManagementOption(
      name: 'provider',
      folderName: 'providers',
      description: 'Provider package',
    ),
    StateManagementOption(
      name: 'riverpod',
      // Riverpod notifiers/providers conventionally live in a `providers/`
      // folder (mutually exclusive with `provider` per feature).
      folderName: 'providers',
      description: 'Riverpod package',
    ),
    StateManagementOption(
      name: 'getx',
      folderName: 'controllers',
      description: 'GetX framework',
    ),
  ];

  /// Get all available state management options
  static List<StateManagementOption> getAllOptions() {
    return List.unmodifiable(_options);
  }

  /// Find a state management option by name
  static StateManagementOption? findByName(String name) {
    final lowerName = name.toLowerCase();
    try {
      return _options.firstWhere((option) => option.name == lowerName);
    } catch (_) {
      return null;
    }
  }

  /// Find a state management option by index (1-based)
  static StateManagementOption? findByIndex(int index) {
    if (index < 1 || index > _options.length) {
      return null;
    }
    return _options[index - 1];
  }
}
