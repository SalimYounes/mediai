/// Represents a single daily weight measurement stored in Firestore.
class WeightEntry {
  final String date; // yyyy-MM-dd
  final double weight; // kg
  final double bmi;
  final String? notes;

  const WeightEntry({
    required this.date,
    required this.weight,
    required this.bmi,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'date': date,
        'weight': weight,
        'bmi': bmi,
        if (notes != null) 'notes': notes,
      };

  factory WeightEntry.fromMap(Map<String, dynamic> map) => WeightEntry(
        date: map['date'] as String,
        weight: (map['weight'] as num).toDouble(),
        bmi: (map['bmi'] as num).toDouble(),
        notes: map['notes'] as String?,
      );

  /// BMI category label (French)
  String get bmiCategory {
    if (bmi < 18.5) return 'Insuffisant';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Surpoids';
    return 'Obèse';
  }
}
