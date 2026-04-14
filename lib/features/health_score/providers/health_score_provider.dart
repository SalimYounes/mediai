import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/core/utils/date_formatter.dart';
import 'package:mediai/features/health_score/data/health_score_repository.dart';
import 'package:mediai/features/health_score/domain/models/health_score_model.dart';

/// Provides a stream of all health scores for the current user.
final userHealthScoresProvider = StreamProvider<List<HealthScoreModel>>((ref) {
  final repository = ref.watch(healthScoreRepositoryProvider);
  if (repository == null) return const Stream.empty();
  return repository.getUserScores();
});

/// Provides the last 7 daily scores for the history chart.
final weeklyHealthScoresProvider = Provider<List<HealthScoreModel>>((ref) {
  final scores = ref.watch(userHealthScoresProvider).valueOrNull ?? [];
  return scores.take(7).toList();
});

/// Provides today's score if it has been calculated.
final todayHealthScoreProvider = Provider<HealthScoreModel?>((ref) {
  final scores = ref.watch(userHealthScoresProvider).valueOrNull ?? [];
  final todayStr = DateFormatter.ymd(DateTime.now());
  
  try {
    return scores.firstWhere((score) => score.date == todayStr);
  } catch (e) {
    return null;
  }
});
