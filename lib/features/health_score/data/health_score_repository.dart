import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/features/health_score/domain/models/health_score_model.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';

final healthScoreRepositoryProvider = Provider<HealthScoreRepository?>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return null;
  return HealthScoreRepository(FirebaseFirestore.instance, user.uid);
});

class HealthScoreRepository {
  final FirebaseFirestore _firestore;
  final String _userId;

  HealthScoreRepository(this._firestore, this._userId);

  CollectionReference get _scoresRef => _firestore.collection('health_scores');

  /// Fetches all scores for the current user, ordered by date descending.
  Stream<List<HealthScoreModel>> getUserScores() {
    return _scoresRef
        .where('userId', isEqualTo: _userId)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map((doc) => HealthScoreModel.fromFirestore(doc)).toList();
      list.sort((a, b) => b.date.compareTo(a.date));
      return list;
    });
  }

  /// Adds a new score for the user.
  Future<void> addScore(HealthScoreModel score) async {
    await _scoresRef.add(score.toFirestore());
  }

  /// Updates an existing score.
  Future<void> updateScore(String id, HealthScoreModel score) async {
    await _scoresRef.doc(id).update(score.toFirestore());
  }
}
