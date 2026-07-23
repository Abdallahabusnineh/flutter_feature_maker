import 'package:flutter_feature_maker/src/application/architecture_advisor.dart';
import 'package:flutter_feature_maker/src/application/state_management_boilerplate.dart';
import 'package:flutter_feature_maker/src/infrastructure/state_management_registry.dart';
import 'package:test/test.dart';

void main() {
  Map<String, String> gen(String smName, String snake) =>
      StateManagementBoilerplate.filesFor(
        StateManagementRegistry.findByName(smName)!,
        snake,
      );

  group('StateManagementBoilerplate — file sets', () {
    test('bloc emits bloc/event/state, all non-empty', () {
      final files = gen('bloc', 'user_profile');
      expect(
          files.keys,
          containsAll([
            'user_profile_bloc.dart',
            'user_profile_event.dart',
            'user_profile_state.dart'
          ]));
      for (final content in files.values) {
        expect(content.trim(), isNotEmpty);
      }
    });

    test('bloc wires part files and a PascalCase Bloc class', () {
      final files = gen('bloc', 'user_profile');
      expect(files['user_profile_bloc.dart'],
          contains('class UserProfileBloc extends Bloc'));
      expect(files['user_profile_bloc.dart'],
          contains("part 'user_profile_event.dart';"));
      expect(files['user_profile_event.dart'],
          contains("part of 'user_profile_bloc.dart';"));
      expect(files['user_profile_state.dart'], contains('UserProfileInitial'));
    });

    test('cubit emits cubit + state only', () {
      final files = gen('cubit', 'cart');
      expect(
          files.keys, unorderedEquals(['cart_cubit.dart', 'cart_state.dart']));
      expect(files['cart_cubit.dart'],
          contains('class CartCubit extends Cubit<CartState>'));
    });

    test('provider emits a single ChangeNotifier file', () {
      final files = gen('provider', 'cart');
      expect(files.keys, ['cart_provider.dart']);
      expect(files['cart_provider.dart'],
          contains('class CartProvider extends ChangeNotifier'));
    });

    test('riverpod emits a Notifier + provider in providers folder naming', () {
      final files = gen('riverpod', 'cart');
      // Idiomatic: _provider.dart (not _riverpod.dart), with a Notifier + provider.
      expect(files.keys, ['cart_provider.dart']);
      final content = files['cart_provider.dart']!;
      expect(
          content, contains('class CartNotifier extends Notifier<CartState>'));
      expect(content, contains('final cartProvider ='));
      expect(content, contains('NotifierProvider<CartNotifier, CartState>'));
    });

    test('getx emits a single GetxController file', () {
      final files = gen('getx', 'cart');
      expect(files.keys, ['cart_controller.dart']);
      expect(files['cart_controller.dart'],
          contains('class CartController extends GetxController'));
    });
  });

  group('ArchitectureAdvisor', () {
    test('Clean + any state management has no advisory', () {
      for (final sm in ['bloc', 'cubit', 'provider', 'riverpod', 'getx']) {
        expect(ArchitectureAdvisor.advise('Clean', sm), isNull, reason: sm);
        expect(ArchitectureAdvisor.advise('CLEAN_SIMPLE', sm), isNull,
            reason: sm);
      }
    });

    test('MVC advises against bloc/cubit, not against getx/provider/riverpod',
        () {
      expect(ArchitectureAdvisor.advise('MVC', 'bloc'), isNotNull);
      expect(ArchitectureAdvisor.advise('MVC', 'cubit'), isNotNull);
      expect(ArchitectureAdvisor.advise('MVC', 'getx'), isNull);
      expect(ArchitectureAdvisor.advise('MVC', 'provider'), isNull);
      expect(ArchitectureAdvisor.advise('MVC', 'riverpod'), isNull);
    });

    test('MVVM advises against bloc/cubit/getx, not against provider/riverpod',
        () {
      expect(ArchitectureAdvisor.advise('MVVM', 'bloc'), isNotNull);
      expect(ArchitectureAdvisor.advise('MVVM', 'cubit'), isNotNull);
      expect(ArchitectureAdvisor.advise('MVVM', 'getx'), isNotNull);
      expect(ArchitectureAdvisor.advise('MVVM', 'provider'), isNull);
      expect(ArchitectureAdvisor.advise('MVVM', 'riverpod'), isNull);
    });

    test('unknown/custom template makes no assumptions', () {
      expect(ArchitectureAdvisor.advise('MyCustom', 'bloc'), isNull);
    });
  });
}
