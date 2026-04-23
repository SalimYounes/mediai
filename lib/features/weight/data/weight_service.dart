import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mediai/features/weight/domain/models/weight_entry.dart';
import 'package:mediai/features/weight/domain/models/weight_goal.dart';

/// Handles all Firestore operations for weight tracking.
/// Collections:
///   users/{uid}/weight_entries  — daily measurements (upserted by date)
///   users/{uid}/weight_goal     — single goal document
class WeightService {
  WeightService._();
  static final instance = WeightService._();
  factory WeightService() => instance;

  final _db = FirebaseFirestore.instance;

  // ── Weight Entries ─────────────────────────────────────────────────────────

  CollectionReference<Map<String, dynamic>> _entriesRef(String uid) =>
      _db.collection('users').doc(uid).collection('weight_entries');

  /// Upserts (create or overwrite) an entry for a given date.
  Future<void> saveEntry(String uid, WeightEntry entry) async {
    await _entriesRef(uid).doc(entry.date).set(entry.toMap());
  }

  /// Returns the last 30 entries ordered by date descending.
  Stream<List<WeightEntry>> entriesStream(String uid) {
    return _entriesRef(uid)
        .orderBy('date', descending: true)
        .limit(30)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => WeightEntry.fromMap(d.data()))
            .toList());
  }

  /// Gets a single entry for today (yyyy-MM-dd), or null if none.
  Future<WeightEntry?> todayEntry(String uid) async {
    final today = _todayString();
    final doc = await _entriesRef(uid).doc(today).get();
    if (!doc.exists || doc.data() == null) return null;
    return WeightEntry.fromMap(doc.data()!);
  }

  // ── Weight Goal ────────────────────────────────────────────────────────────

  DocumentReference<Map<String, dynamic>> _goalRef(String uid) =>
      _db.collection('users').doc(uid).collection('weight_goal').doc('goal');

  Future<void> saveGoal(String uid, WeightGoal goal) async {
    await _goalRef(uid).set(goal.toMap());
  }

  Stream<WeightGoal?> goalStream(String uid) {
    return _goalRef(uid).snapshots().map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return WeightGoal.fromMap(snap.data()!);
    });
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  static String _todayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
