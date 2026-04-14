// Everything the user fills in the 3-step consultation form
class ConsultationFormData {
  final String name;
  final int age;
  final String sex;
  final double? weight;  // kg
  final double? height;  // cm
  final String symptomsText;
  final List<String> selectedSymptoms;
  final String duration;
  final int intensity;        // 1–10
  final String medications;
  final String allergies;
  final String chronicConditions;
  final String familyHistory;
  final String lastDoctorVisit;

  const ConsultationFormData({
    required this.name,
    required this.age,
    required this.sex,
    this.weight,
    this.height,
    required this.symptomsText,
    required this.selectedSymptoms,
    this.duration = '',
    this.intensity = 5,
    this.medications = '',
    this.allergies = '',
    this.chronicConditions = '',
    this.familyHistory = '',
    this.lastDoctorVisit = '',
  });
}
