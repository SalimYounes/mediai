import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';
import 'package:mediai/features/profile/providers/profile_provider.dart';
import 'package:mediai/features/weight/data/weight_ai_service.dart';
import 'package:mediai/features/weight/data/weight_service.dart';
import 'package:mediai/features/weight/domain/models/weight_entry.dart';
import 'package:mediai/features/weight/domain/models/weight_goal.dart';

// ── UID helper ─────────────────────────────────────────────────────────────
final _uidProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).valueOrNull?.uid;
});

// ── Stream: all entries (last 30 days) ────────────────────────────────────
final weightEntriesProvider = StreamProvider<List<WeightEntry>>((ref) {
  final uid = ref.watch(_uidProvider);
  if (uid == null) return const Stream.empty();
  return WeightService.instance.entriesStream(uid);
});

// ── Stream: goal document ──────────────────────────────────────────────────
final weightGoalProvider = StreamProvider<WeightGoal?>((ref) {
  final uid = ref.watch(_uidProvider);
  if (uid == null) return const Stream.empty();
  return WeightService.instance.goalStream(uid);
});

// ── Today's entry shortcut ─────────────────────────────────────────────────
final todayWeightEntryProvider = Provider<WeightEntry?>((ref) {
  final entries = ref.watch(weightEntriesProvider).valueOrNull ?? [];
  if (entries.isEmpty) return null;
  final today = _todayString();
  try {
    return entries.firstWhere((e) => e.date == today);
  } catch (_) {
    return null;
  }
});

// ── Selected weight in the picker (local UI state) ─────────────────────────
final selectedWeightProvider = StateProvider<double>((ref) {
  // Default to profile weight or 70 kg
  final profile = ref.read(profileProvider);
  return profile.weight ?? 70.0;
});

// ── Weight save state ──────────────────────────────────────────────────────
enum WeightSaveStatus { idle, saving, success, error }

class WeightSaveNotifier extends StateNotifier<WeightSaveStatus> {
  final Ref _ref;
  WeightSaveNotifier(this._ref) : super(WeightSaveStatus.idle);

  Future<bool> saveCurrentWeight({String? notes}) async {
    final uid = _ref.read(_uidProvider);
    if (uid == null) return false;

    final weight = _ref.read(selectedWeightProvider);
    final profile = _ref.read(profileProvider);
    final height = profile.height ?? 170.0;
    final h = height / 100;
    final bmi = weight / (h * h);

    state = WeightSaveStatus.saving;
    try {
      final today = _todayString();
      await WeightService.instance.saveEntry(
        uid,
        WeightEntry(date: today, weight: weight, bmi: bmi, notes: notes),
      );
      
      // Sync weight with global user profile
      await _ref.read(profileProvider.notifier).update(weight: weight);
      
      state = WeightSaveStatus.success;
      await Future.delayed(const Duration(seconds: 2));
      state = WeightSaveStatus.idle;
      return true;
    } catch (_) {
      state = WeightSaveStatus.error;
      await Future.delayed(const Duration(seconds: 2));
      state = WeightSaveStatus.idle;
      return false;
    }
  }
}

final weightSaveProvider =
    StateNotifierProvider<WeightSaveNotifier, WeightSaveStatus>(
  (ref) => WeightSaveNotifier(ref),
);

// ── Goal save ──────────────────────────────────────────────────────────────
final weightGoalNotifierProvider = Provider((ref) {
  return _GoalSaver(ref);
});

class _GoalSaver {
  final Ref _ref;
  _GoalSaver(this._ref);

  Future<void> saveGoal(WeightGoal goal) async {
    final uid = _ref.read(_uidProvider);
    if (uid == null) return;
    await WeightService.instance.saveGoal(uid, goal);
  }
}

// ── AI analysis state ──────────────────────────────────────────────────────
class WeightAiState {
  final bool loading;
  final WeightAiResult? result;
  final String? error;
  const WeightAiState({this.loading = false, this.result, this.error});
  WeightAiState copyWith({bool? loading, WeightAiResult? result, String? error}) =>
      WeightAiState(
        loading: loading ?? this.loading,
        result: result ?? this.result,
        error: error ?? this.error,
      );
}

class WeightAiNotifier extends StateNotifier<WeightAiState> {
  final Ref _ref;
  WeightAiNotifier(this._ref) : super(const WeightAiState());

  Future<void> analyze() async {
    final profile = _ref.read(profileProvider);
    final entries = _ref.read(weightEntriesProvider).valueOrNull ?? [];
    final goal = _ref.read(weightGoalProvider).valueOrNull;
    final currentWeight = _ref.read(selectedWeightProvider);

    final height = profile.height ?? 170.0;
    final h = height / 100;
    final bmi = currentWeight / (h * h);
    final last7 = entries.take(7).map((e) => e.weight).toList();

    state = state.copyWith(loading: true, error: null);
    try {
      final result = await WeightAiService.instance.analyzeProgress(
        currentWeight: currentWeight,
        currentBmi: bmi,
        goalWeight: goal?.targetWeight,
        age: profile.age,
        gender: profile.sex,
        last7Weights: last7,
        targetDate: goal?.targetDate,
      );
      state = state.copyWith(loading: false, result: result);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  void reset() => state = const WeightAiState();
}

final weightAiProvider =
    StateNotifierProvider<WeightAiNotifier, WeightAiState>(
  (ref) => WeightAiNotifier(ref),
);

// ── Milestone detection ────────────────────────────────────────────────────
/// Returns true if saving today crosses a 5 kg milestone toward goal.
final weightMilestoneProvider = Provider<bool>((ref) {
  final entries = ref.watch(weightEntriesProvider).valueOrNull ?? [];
  final goal = ref.watch(weightGoalProvider).valueOrNull;
  if (goal == null || entries.length < 2) return false;

  final current = entries.first.weight;
  final previous = entries.length > 1 ? entries[1].weight : goal.startWeight;
  final startW = goal.startWeight;
  final targetW = goal.targetWeight;

  final totalChange = (startW - targetW).abs();
  if (totalChange == 0) return false;

  final prevProgress = ((startW - previous).abs() / totalChange) * 100;
  final currProgress = ((startW - current).abs() / totalChange) * 100;

  // Fire confetti every 5% progress milestone crossed
  final prevStep = (prevProgress / 5).floor();
  final currStep = (currProgress / 5).floor();
  return currStep > prevStep;
});

String _todayString() {
  final now = DateTime.now();
  return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
}
