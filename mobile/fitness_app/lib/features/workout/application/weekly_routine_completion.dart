import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final weeklyRoutineCompletionProvider =
    AsyncNotifierProvider<WeeklyRoutineCompletion, Set<String>>(
  WeeklyRoutineCompletion.new,
);

class WeeklyRoutineCompletion extends AsyncNotifier<Set<String>> {
  static const _storageKey = 'weekly_routine_completed_blocks';
  late SharedPreferences _preferences;
  Future<void> _lastWrite = Future.value();

  @override
  Future<Set<String>> build() async {
    _preferences = await SharedPreferences.getInstance();
    return _preferences.getStringList(_storageKey)?.toSet() ?? {};
  }

  Future<void> toggle(String key) async {
    final current = state.valueOrNull;
    if (current == null) return;
    final next = {...current};
    if (!next.remove(key)) next.add(key);
    state = AsyncData(next);
    Future<void> persist() async {
      if (!await _preferences.setStringList(_storageKey, next.toList())) {
        throw StateError('Unable to save weekly routine completion.');
      }
    }

    final previousWrite = _lastWrite;
    _lastWrite = previousWrite.then(
      (_) => persist(),
      onError: (Object _, StackTrace __) => persist(),
    );
    await _lastWrite;
  }
}
