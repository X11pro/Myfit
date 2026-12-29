import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_env.dart';
import '../../../shared/app_state.dart';
import '../domain/weekly_workout_routine.dart';

final weeklyWorkoutRoutineProvider =
    NotifierProvider<WeeklyWorkoutRoutineNotifier, WorkoutRoutineLibrary>(
  WeeklyWorkoutRoutineNotifier.new,
);

class WeeklyWorkoutRoutineNotifier extends Notifier<WorkoutRoutineLibrary> {
  static const _storageKey = 'weekly_workout_routine';
  String? _scopeKey;
  int _loadToken = 0;
  Future<void> _pendingWrite = Future.value();

  @override
  WorkoutRoutineLibrary build() {
    ref.listen<AppState>(appStateProvider, (_, next) {
      if (!next.isLoading) unawaited(_loadScope(next.userId));
    });
    Future<void>.microtask(() async {
      final account = ref.read(appStateProvider);
      if (!account.isLoading) await _loadScope(account.userId);
    });
    return const WorkoutRoutineLibrary();
  }

  Future<void> setDayBlocks(
    String routineId,
    int weekday,
    List<WorkoutRoutineBlock> blocks,
  ) async {
    final existing = state.routines.where((r) => r.id == routineId).firstOrNull;
    if (existing == null) return;
    if (increasesRoutineMovementDuplicates(
        existing.blocksByWeekday[weekday] ?? const [], blocks)) {
      return;
    }
    state = state.copyWith(
      routines: [
        for (final routine in state.routines)
          if (routine.id == routineId)
            routine.copyWithDay(weekday, blocks)
          else
            routine,
      ],
    );
    await _persistAndSync();
  }

  Future<bool> appendDayExercises(String routineId, int weekday,
      List<WorkoutRoutineExercise> exercises) async {
    final routine = state.routines.where((r) => r.id == routineId).firstOrNull;
    if (routine == null) return false;
    final blocks = routine.blocksByWeekday[weekday] ?? const [];
    final names = {
      for (final block in blocks)
        for (final exercise in block.exercises)
          routineNameKey(exercise.exerciseName),
    };
    final extraBlocks = [
      for (final exercise in exercises)
        if (names.add(routineNameKey(exercise.exerciseName)))
          WorkoutRoutineBlock(
            type: WorkoutRoutineBlockType.normal,
            exercises: [exercise],
          ),
    ];
    if (extraBlocks.isEmpty) return false;
    await setDayBlocks(routineId, weekday, [...blocks, ...extraBlocks]);
    return true;
  }

  bool routineNameInUse(String name, {String? exceptId}) =>
      state.routines.any((r) =>
          r.id != exceptId && routineNameKey(r.name) == routineNameKey(name));

  Future<void> createRoutine(String name) async {
    if (name.trim().isEmpty || routineNameInUse(name)) return;
    final routine = WeeklyWorkoutRoutine(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
    );
    state = state.copyWith(
      routines: [...state.routines, routine],
      activeRoutineId: routine.id,
    );
    await _persistAndSync();
  }

  Future<void> selectRoutine(String routineId) async {
    state = state.copyWith(activeRoutineId: routineId);
    await _persistAndSync();
  }

  Future<void> renameRoutine(String routineId, String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty ||
        routineNameInUse(trimmedName, exceptId: routineId)) {
      return;
    }
    state = state.copyWith(
      routines: [
        for (final routine in state.routines)
          if (routine.id == routineId)
            WeeklyWorkoutRoutine(
              id: routine.id,
              name: trimmedName,
              blocksByWeekday: routine.blocksByWeekday,
            )
          else
            routine,
      ],
    );
    await _persistAndSync();
  }

  Future<void> deleteRoutine(String routineId) async {
    final routines = state.routines
        .where((routine) => routine.id != routineId)
        .toList(growable: false);
    state = WorkoutRoutineLibrary(
      routines: routines,
      activeRoutineId: routines.isEmpty ? null : routines.first.id,
    );
    await _persistAndSync();
  }

  Future<void> refreshFromRemote() async {
    await _pendingWrite;
    await _rehydrateRemote(ref.read(appStateProvider).userId, ++_loadToken);
  }

  String _keyFor(String? userId) =>
      userId == null ? _storageKey : '$_storageKey:$userId';

  Future<void> _loadScope(String? userId) async {
    final key = _keyFor(userId);
    if (_scopeKey == key) return;
    _scopeKey = key;
    final token = ++_loadToken;
    state = const WorkoutRoutineLibrary();
    final prefs = await SharedPreferences.getInstance();
    if (token != _loadToken) return;
    final rawRoutine = prefs.getString(key);
    try {
      if (rawRoutine != null && rawRoutine.isNotEmpty) {
        final decoded =
            Map<String, dynamic>.from(jsonDecode(rawRoutine) as Map);
        if (decoded.containsKey('routines')) {
          state = WorkoutRoutineLibrary.fromJson(decoded);
        } else {
          final routine = WeeklyWorkoutRoutine.fromJson(decoded);
          final migrated = WeeklyWorkoutRoutine(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            name: routine.name,
            blocksByWeekday: routine.blocksByWeekday,
          );
          state = WorkoutRoutineLibrary(
            routines: [migrated],
            activeRoutineId: migrated.id,
          );
          await prefs.setString(key, jsonEncode(state.toJson()));
        }
      }
    } catch (_) {
      state = const WorkoutRoutineLibrary();
    }
    await _rehydrateRemote(userId, token);
  }

  Future<void> _persistAndSync() async {
    final userId = ref.read(appStateProvider).userId;
    final library = state.toJson();
    ++_loadToken;
    final previous = _pendingWrite;
    Future<void> save() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyFor(userId), jsonEncode(library));
      if (userId == null || !AppEnv.hasSupabaseConfig) return;
      final client = Supabase.instance.client;
      if (client.auth.currentUser?.id != userId) return;
      try {
        await client.from('workout_routines').upsert({
          'user_id': userId,
          'library': library,
        }, onConflict: 'user_id');
      } catch (_) {
        // The local copy remains available while offline.
      }
    }

    await (_pendingWrite =
        previous.then((_) => save(), onError: (Object _) => save()));
  }

  Future<void> _rehydrateRemote(String? userId, int token) async {
    if (userId == null || !AppEnv.hasSupabaseConfig) return;
    final client = Supabase.instance.client;
    if (client.auth.currentUser?.id != userId) return;
    try {
      final row = await client
          .from('workout_routines')
          .select('library')
          .eq('user_id', userId)
          .maybeSingle();
      if (row == null || token != _loadToken) return;
      final library = WorkoutRoutineLibrary.fromJson(
        Map<String, dynamic>.from(row['library'] as Map),
      );
      final prefs = await SharedPreferences.getInstance();
      if (token != _loadToken) return;
      state = library;
      await prefs.setString(_keyFor(userId), jsonEncode(library.toJson()));
    } catch (_) {
      // Keep the local routine library available while offline or before migration.
    }
  }
}
