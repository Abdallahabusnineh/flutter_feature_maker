/// Represents a feature template with a name and list of folder paths
class Template {
  final String name;
  final List<String> folders;
  final bool isBuiltIn;

  const Template({
    required this.name,
    required this.folders,
    this.isBuiltIn = false,
  });

  /// Creates a copy with modified properties
  Template copyWith({
    String? name,
    List<String>? folders,
    bool? isBuiltIn,
  }) {
    return Template(
      name: name ?? this.name,
      folders: folders ?? this.folders,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }

  @override
  String toString() => 'Template(name: $name, folders: ${folders.length})';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Template && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}

