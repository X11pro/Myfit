import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_env.dart';
import '../../dashboard/application/daily_weight_controller.dart';
import '../../food/application/manual_food_entries_controller.dart';
import '../../workout/application/manual_workout_controller.dart';
import '../../workout/application/weekly_workout_routine_controller.dart';
import '../../workout/application/weekly_routine_completion.dart';
import '../../../shared/app_state.dart';

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref);
});

class AuthController {
  AuthController(this._ref);

  final Ref _ref;
  Future<void>? _guestSignIn;

  Future<void> continueAsGuest() async {
    if (!AppEnv.hasSupabaseConfig) return;
    final pending = _guestSignIn;
    if (pending != null) return pending;

    try {
      await (_guestSignIn = _openGuestSession());
    } finally {
      _guestSignIn = null;
    }
  }

  Future<void> _openGuestSession() async {
    final auth = Supabase.instance.client.auth;
    if (auth.currentSession != null) return;
    final notifier = _ref.read(appStateProvider.notifier);
    notifier.setLoading(true);
    try {
      final response = await auth.signInAnonymously();
      final session = response.session;
      if (session == null) throw StateError('Guest session was not created.');
      await notifier.restoreSession(session);
    } finally {
      notifier.setLoading(false);
    }
  }

  Future<void> sendSignInCode(String email, {bool linkGuest = false}) async {
    if (!AppEnv.hasSupabaseConfig) {
      throw StateError('Missing SUPABASE_URL and SUPABASE_ANON_KEY.');
    }

    final notifier = _ref.read(appStateProvider.notifier);
    notifier.setLoading(true);

    try {
      final auth = Supabase.instance.client.auth;
      if (linkGuest) {
        if (auth.currentUser?.isAnonymous != true) {
          throw StateError('A guest session is required.');
        }
        await auth.updateUser(UserAttributes(email: email));
      } else {
        if (auth.currentUser?.isAnonymous == true) {
          throw StateError('Link an email from your guest account.');
        }
        await auth.signInWithOtp(email: email, shouldCreateUser: true);
      }
    } finally {
      notifier.setLoading(false);
    }
  }

  Future<void> verifySignInCode({
    required String email,
    required String token,
    bool linkGuest = false,
  }) async {
    if (!AppEnv.hasSupabaseConfig) {
      throw StateError('Missing SUPABASE_URL and SUPABASE_ANON_KEY.');
    }

    final notifier = _ref.read(appStateProvider.notifier);
    notifier.setLoading(true);

    try {
      final auth = Supabase.instance.client.auth;
      final userBeforeVerification = auth.currentUser;
      if (linkGuest != (userBeforeVerification?.isAnonymous == true)) {
        throw StateError('The sign-in session has changed.');
      }
      final response = await auth.verifyOTP(
        email: email,
        token: token,
        type: linkGuest ? OtpType.emailChange : OtpType.email,
      );
      if (linkGuest) {
        final refreshed = await auth.refreshSession();
        if (refreshed.user?.id != userBeforeVerification?.id ||
            refreshed.user?.isAnonymous != false) {
          throw StateError('The email was not linked to this guest session.');
        }
      }
      await notifier.restoreSession(auth.currentSession ?? response.session);
    } catch (_) {
      notifier.setLoading(false);
      rethrow;
    }
  }

  Future<void> signOut() async {
    if (!AppEnv.hasSupabaseConfig) {
      _ref.read(appStateProvider.notifier).reset();
      return;
    }

    await Supabase.instance.client.auth.signOut();
  }

  Future<void> clearLocalSyncedData(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final ownsLegacyHistory = prefs.getString(localHistoryOwnerKey) == userId;
    final keys = prefs.getKeys().where((key) =>
        key.endsWith(':$userId') ||
        (ownsLegacyHistory &&
            const {
              localHistoryOwnerKey,
              'daily_weight_entries',
              'manual_food_entries',
              'manual_workout_sessions',
            }.contains(key)));
    for (final key in keys) {
      await prefs.remove(key);
    }
    if (!kIsWeb) {
      final directory = await getApplicationDocumentsDirectory();
      final photos = Directory('${directory.path}/meal_photos/$userId');
      if (await photos.exists()) await photos.delete(recursive: true);
    }
    _ref.invalidate(dailyWeightEntriesProvider);
    _ref.invalidate(manualFoodEntriesProvider);
    _ref.invalidate(manualWorkoutSessionsProvider);
    _ref.invalidate(weeklyWorkoutRoutineProvider);
    _ref.invalidate(weeklyRoutineCompletionProvider);
  }
}
