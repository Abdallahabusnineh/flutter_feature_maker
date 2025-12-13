import 'storage_scope.dart';

/// Represents a feature template with a name and list of folder paths
class Template {
  final String name;
  final List<String> folders;
  final bool isBuiltIn;
  final String? description;
  final StorageScope? source; // null for built-in

  const Template({
    required this.name,
    required this.folders,
    this.isBuiltIn = false,
    this.description,
    this.source,
  });

  /// Creates a copy with modified properties
  Template copyWith({
    String? name,
    List<String>? folders,
    bool? isBuiltIn,
    String? description,
    StorageScope? source,
  }) {
    return Template(
      name: name ?? this.name,
      folders: folders ?? this.folders,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      description: description ?? this.description,
      source: source ?? this.source,
    );
  }

  /// Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'folders': folders,
      if (description != null && description!.isNotEmpty)
        'description': description,
    };
  }

  /// Create from JSON
  factory Template.fromJson(String name, Map<String, dynamic> json,
      {StorageScope? source}) {
    return Template(
      name: name,
      folders: List<String>.from(json['folders'] as List),
      description: json['description'] as String?,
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
