import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/config/app_env.dart';

typedef ExerciseDemo = ({String videoUrl, String? imageUrl});
typedef ExerciseDemoMatch = ({String id, String name, String equipment});
typedef ExerciseDemoResult = ({
  ExerciseDemo? media,
  List<String> options,
  List<String> relatedOptions,
});

final exerciseDemoProvider = FutureProvider.autoDispose
    .family<ExerciseDemoResult, String>((ref, name) async =>
        _parseDemo(await _requestDemo({'exerciseName': name})));

final exerciseDemoPreviewProvider = FutureProvider.autoDispose
    .family<ExerciseDemoResult, String>(
        (ref, id) async => _parseDemo(await _requestDemo({'previewId': id})));

final exerciseDemoSearchProvider = FutureProvider.autoDispose
    .family<List<ExerciseDemoMatch>, String>((ref, search) async {
  final payload = await _requestDemo({'search': search});
  return [
    for (final match in (payload['matches'] as List? ?? const [])
        .whereType<Map<String, dynamic>>())
      (
        id: match['id'] as String,
        name: match['name'] as String,
        equipment: match['equipment'] as String,
      ),
  ];
});

Future<Map<String, dynamic>> _requestDemo(Map<String, String> body) async {
  if (!AppEnv.hasSupabaseConfig ||
      Supabase.instance.client.auth.currentSession == null) {
    throw const ExerciseDemoSignInRequired();
  }
  final response = await Supabase.instance.client.functions
      .invoke('exercise-demo', body: body)
      .timeout(const Duration(seconds: 15));
  return response.data as Map<String, dynamic>;
}

ExerciseDemoResult _parseDemo(Map<String, dynamic> payload) {
  final demo = payload['data'] as Map<String, dynamic>?;
  return (
    media: demo == null
        ? null
        : (
            videoUrl: demo['videoUrl'] as String,
            imageUrl: demo['imageUrl'] as String?,
          ),
    options: (payload['options'] as List?)?.whereType<String>().toList() ?? [],
    relatedOptions:
        (payload['relatedOptions'] as List?)?.whereType<String>().toList() ??
            [],
  );
}

class ExerciseDemoSignInRequired implements Exception {
  const ExerciseDemoSignInRequired();
}
