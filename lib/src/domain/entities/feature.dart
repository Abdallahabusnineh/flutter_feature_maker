import 'state_management_option.dart';
import 'template.dart';

/// Represents a feature to be created
class Feature {
  final String name;
  final String snakeCaseName;
  final Template template;
  final StateManagementOption stateManagement;
  final List<String> resolvedFolders;

  const Feature({
    required this.name,
    required this.snakeCaseName,
    required this.template,
    required this.stateManagement,
    required this.resolvedFolders,
  });

  @override
  String toString() => 'Feature(name: $name, template: ${template.name})';
}

