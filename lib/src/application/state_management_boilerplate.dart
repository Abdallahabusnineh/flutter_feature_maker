import '../domain/entities/state_management_option.dart';
import '../utils/string_utils.dart';

/// Pure, I/O-free generator that maps a [StateManagementOption] to the set of
/// source files (filename → contents) that should be scaffolded for a feature.
///
/// Kept separate from any file system so the generated boilerplate can be
/// unit-tested directly, and so both Clean-style (`presentation/<sm>`) and
/// MVC/MVVM-style (`controllers/` or `viewmodels/`) layouts share one source of
/// truth for what a state-management folder contains.
class StateManagementBoilerplate {
  const StateManagementBoilerplate._();

  /// Files to generate for [option], keyed by file name, for a feature whose
  /// snake_case name is [snakeName]. Each value is a minimal, compiling
  /// skeleton for that library so the developer starts from working code
  /// instead of an empty file.
  static Map<String, String> filesFor(
    StateManagementOption option,
    String snakeName,
  ) {
    final pascal = StringUtils.toPascalCase(snakeName);
    switch (option.name) {
      case 'bloc':
        return _bloc(snakeName, pascal);
      case 'cubit':
        return _cubit(snakeName, pascal);
      case 'provider':
        return _provider(snakeName, pascal);
      case 'riverpod':
        return _riverpod(snakeName, pascal);
      case 'getx':
        return _getx(snakeName, pascal);
      default:
        return const {};
    }
  }

  static String _lowerCamel(String pascal) =>
      pascal.isEmpty ? pascal : pascal[0].toLowerCase() + pascal.substring(1);

  static Map<String, String> _bloc(String snake, String pascal) => {
        '${snake}_bloc.dart': '''import 'package:flutter_bloc/flutter_bloc.dart';

part '${snake}_event.dart';
part '${snake}_state.dart';

class ${pascal}Bloc extends Bloc<${pascal}Event, ${pascal}State> {
  ${pascal}Bloc() : super(${pascal}Initial()) {
    on<${pascal}Event>((event, emit) {
      // TODO: handle events and emit new states.
    });
  }
}
''',
        '${snake}_event.dart': '''part of '${snake}_bloc.dart';

sealed class ${pascal}Event {
  const ${pascal}Event();
}
''',
        '${snake}_state.dart': '''part of '${snake}_bloc.dart';

sealed class ${pascal}State {
  const ${pascal}State();
}

final class ${pascal}Initial extends ${pascal}State {
  const ${pascal}Initial();
}
''',
      };

  static Map<String, String> _cubit(String snake, String pascal) => {
        '${snake}_cubit.dart':
            '''import 'package:flutter_bloc/flutter_bloc.dart';

part '${snake}_state.dart';

class ${pascal}Cubit extends Cubit<${pascal}State> {
  ${pascal}Cubit() : super(const ${pascal}Initial());

  // TODO: add methods that call emit(...) with new states.
}
''',
        '${snake}_state.dart': '''part of '${snake}_cubit.dart';

sealed class ${pascal}State {
  const ${pascal}State();
}

final class ${pascal}Initial extends ${pascal}State {
  const ${pascal}Initial();
}
''',
      };

  static Map<String, String> _provider(String snake, String pascal) => {
        '${snake}_provider.dart':
            '''import 'package:flutter/foundation.dart';

/// ChangeNotifier for the $snake feature.
class ${pascal}Provider extends ChangeNotifier {
  // TODO: expose state via getters and call notifyListeners() on change.
  //
  // Register with: ChangeNotifierProvider(create: (_) => ${pascal}Provider())
}
''',
      };

  static Map<String, String> _riverpod(String snake, String pascal) {
    final varName = '${_lowerCamel(pascal)}Provider';
    return {
      '${snake}_provider.dart':
          '''import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Immutable state for the $snake feature.
class ${pascal}State {
  const ${pascal}State();
}

/// Notifier that exposes and mutates [${pascal}State].
class ${pascal}Notifier extends Notifier<${pascal}State> {
  @override
  ${pascal}State build() => const ${pascal}State();

  // TODO: add methods that assign a new value to `state`.
}

final $varName =
    NotifierProvider<${pascal}Notifier, ${pascal}State>(${pascal}Notifier.new);
''',
    };
  }

  static Map<String, String> _getx(String snake, String pascal) => {
        '${snake}_controller.dart': '''import 'package:get/get.dart';

class ${pascal}Controller extends GetxController {
  // TODO: declare reactive state, e.g. `final count = 0.obs;`

  // Override GetX lifecycle hooks as needed, e.g.:
  // @override
  // void onInit() {
  //   super.onInit();
  //   // initialize controller (fetch data, set up listeners, ...).
  // }
}
''',
      };
}
