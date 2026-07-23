import 'package:flutter_feature_maker/src/domain/repositories/i_user_input.dart';

/// [IUserInput] that replays a fixed queue of answers. Returns null once the
/// queue is exhausted, mimicking end-of-input on piped stdin.
class FakeUserInput implements IUserInput {
  final List<String?> _responses;
  int _index = 0;

  FakeUserInput(this._responses);

  String? _next() => _index < _responses.length ? _responses[_index++] : null;

  @override
  String? prompt(String message) => _next();

  @override
  String? readLine() => _next();

  @override
  bool confirm(String message) {
    final answer = _next()?.toLowerCase();
    return answer == 'y' || answer == 'yes';
  }

  @override
  List<String> readMultipleLines(String prompt) => const [];
}
