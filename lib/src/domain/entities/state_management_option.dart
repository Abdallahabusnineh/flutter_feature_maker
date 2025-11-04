/// Represents a state management option
class StateManagementOption {
  final String name;
  final String folderName;
  final String description;

  const StateManagementOption({
    required this.name,
    required this.folderName,
    required this.description,
  });

  @override
  String toString() => name;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is StateManagementOption && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}

