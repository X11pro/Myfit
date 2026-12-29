import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/app_state.dart';

final weeklyRoutineCompletionProvider =
    AsyncNotifierProvider<WeeklyRoutineCompletion, Set<String>>(
  WeeklyRoutineCompletion.new,
);

class WeeklyRoutineCompletion extends AsyncNotifier<Set<String>> {
  static const _storageKey = 'weekly_routine_completed_blocks';
  Future<void> _lastWrite = Future.value();

  String _keyFor(String? userId) =>
      userId == null ? _storageKey : '$_storageKey:$userId';

  @override
  Future<Set<String>> build() async {
    final userId = ref.watch(appStateProvider.select((state) => state.userId));
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_keyFor(userId))?.toSet() ?? {};
  }

  Future<void> toggle(String key) async {
    final current = state.asData?.value;
    if (current == null) return;
    final storageKey = _keyFor(ref.read(appStateProvider).userId);
    final next = {...current};
    if (!next.remove(key)) next.add(key);
    state = AsyncData(next);
    Future<void> persist() async {
      final preferences = await SharedPreferences.getInstance();
      if (!await preferences.setStringList(storageKey, next.toList())) {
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
