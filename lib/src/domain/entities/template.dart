import 'storage_scope.dart';

/// Represents a feature template with a name and list of folder paths
class Template {
  final String name;
  final List<String> folders;
  final bool isBuiltIn;
  final String? description;
  final StorageScope? source; // null for built-in
  final String?
      stateManagement; // Detected state management type (e.g., 'bloc', 'provider')

  const Template({
    required this.name,
    required this.folders,
    this.isBuiltIn = false,
    this.description,
    this.source,
    this.stateManagement,
  });

  /// Creates a copy with modified properties
  Template copyWith({
    String? name,
    List<String>? folders,
    bool? isBuiltIn,
    String? description,
    StorageScope? source,
    String? stateManagement,
  }) {
    return Template(
      name: name ?? this.name,
      folders: folders ?? this.folders,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      description: description ?? this.description,
      source: source ?? this.source,
      stateManagement: stateManagement ?? this.stateManagement,
    );
  }

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'folders': folders,
      if (description != null && description!.isNotEmpty)
        'description': description,
      if (stateManagement != null && stateManagement!.isNotEmpty)
        'stateManagement': stateManagement,
    };
  }

  /// Create from JSON
  factory Template.fromJson(String name, Map<String, dynamic> json,
      {StorageScope? source}) {
    return Template(
      name: name,
      folders: List<String>.from(json['folders'] as List),
      description: json['description'] as String?,
      stateManagement: json['stateManagement'] as String?,
      isBuiltIn: false,
      source: source,
    );
  }

  @override
  String toString() =>
      'Template(name: $name, folders: ${folders.length}, source: $source)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Template && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}
