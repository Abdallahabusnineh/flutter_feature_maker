import '../domain/entities/state_management_option.dart';
import '../infrastructure/state_management_registry.dart';

/// Service for listing state management options
class ListStateManagementService {
  /// Get all available state management options
  List<StateManagementOption> getAllOptions() {
    return StateManagementRegistry.getAllOptions();
  }

  /// Find a state management option by name or index
  StateManagementOption? findOption(String input) {
    // Try to parse as index
    final index = int.tryParse(input);
    if (index != null) {
      return StateManagementRegistry.findByIndex(index);
    }

    // Try to find by name
    return StateManagementRegistry.findByName(input);
  }
}

