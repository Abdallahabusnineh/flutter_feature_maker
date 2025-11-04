import '../../application/list_state_management_service.dart';
import 'base_command.dart';

/// Command to list all state management options
class ListStateManagementCommand extends BaseCommand {
  final ListStateManagementService stateManagementService;

  ListStateManagementCommand({
    required super.printer,
    required this.stateManagementService,
  });

  @override
  Future<void> execute() async {
    final options = stateManagementService.getAllOptions();
    printer.printStateManagementOptions(options);
  }
}

