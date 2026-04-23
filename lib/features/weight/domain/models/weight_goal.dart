/// Represents the user's weight goal stored in Firestore.
class WeightGoal {
  final double targetWeight; // kg
  final double startWeight; // kg at the time the goal was set
  final String startDate; // yyyy-MM-dd
  final String targetDate; // yyyy-MM-dd

  const WeightGoal({
    required this.targetWeight,
    required this.startWeight,
    required this.startDate,
    required this.targetDate,
  });

  Map<String, dynamic> toMap() => {
        'target_weight': targetWeight,
        'start_weight': startWeight,
        'start_date': startDate,
        'target_date': targetDate,
      };

  factory WeightGoal.fromMap(Map<String, dynamic> map) => WeightGoal(
        targetWeight: (map['target_weight'] as num).toDouble(),
        startWeight: (map['start_weight'] as num).toDouble(),
        startDate: map['start_date'] as String,
        targetDate: map['target_date'] as String,
      );

  /// Progress as 0.0–1.0 (clamped). Works for both weight loss and gain goals.
  double progressFraction(double currentWeight) {
    final total = (startWeight - targetWeight).abs();
    if (total == 0) return 1.0;
    final done = (startWeight - currentWeight).abs();
    return (done / total).clamp(0.0, 1.0);
  }

  /// Weeks remaining from today to target date.
  int weeksRemaining() {
    final target = DateTime.parse(targetDate);
    final diff = target.difference(DateTime.now());
    return (diff.inDays / 7).ceil().clamp(0, 9999);
  }

  /// Daily kg change needed to reach goal in time.
  double dailyChangeNeeded(double currentWeight) {
    final weeks = weeksRemaining();
    if (weeks == 0) return 0;
    return (targetWeight - currentWeight) / (weeks * 7);
  }
}
