import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mediai/features/consultation/domain/models/consultation_form_data.dart';
import 'package:mediai/features/consultation/domain/models/consultation_model.dart';
import 'package:mediai/features/consultation/domain/models/diagnosis_result.dart';
import 'package:mediai/features/auth/providers/auth_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

// ── Database provider ─────────────────────────────────────────────────────
import 'package:mediai/core/database/app_database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

// ── History stream ─────────────────────────────────────────────────────────
final historyProvider = StreamProvider<List<ConsultationModel>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return const Stream.empty();
  
  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('consultations')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((doc) => ConsultationModel.fromJson(doc.data(), doc.id)).toList());
});

// ── Recent consultations ───────────────────────────────────────────────────
final recentConsultationsProvider = FutureProvider<List<ConsultationModel>>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return [];
  
  final snap = await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .collection('consultations')
      .orderBy('createdAt', descending: true)
      .limit(3)
      .get();
      
  return snap.docs.map((doc) => ConsultationModel.fromJson(doc.data(), doc.id)).toList();
});

// ── Form state (multi-step) ───────────────────────────────────────────────

class ConsultationFormState {
  // Step 1: Personal info
  final String name;
  final String age;
  final String sex;
  final String weight;
  final String height;

  // Step 2: Symptoms
  final String symptomsText;
  final List<String> selectedSymptoms;
  final String duration;
  final double intensity;

  // Step 3: Medical context
  final String medications;
  final String allergies;
  final String chronicConditions;
  final String familyHistory;
  final String lastDoctorVisit;
  final bool hasMedicationsOverride;
  final bool hasAllergiesOverride;

  // Navigation
  final int currentStep;

  const ConsultationFormState({
    this.name = '',
    this.age = '',
    this.sex = 'Homme',
    this.weight = '',
    this.height = '',
    this.symptomsText = '',
    this.selectedSymptoms = const [],
    this.duration = '< 24h',
    this.intensity = 5,
    this.medications = '',
    this.allergies = '',
    this.chronicConditions = '',
    this.familyHistory = '',
    this.lastDoctorVisit = '',
    this.hasMedicationsOverride = false,
    this.hasAllergiesOverride = false,
    this.currentStep = 0,
  });

  ConsultationFormState copyWith({
    String? name,
    String? age,
    String? sex,
    String? weight,
    String? height,
    String? symptomsText,
    List<String>? selectedSymptoms,
    String? duration,
    double? intensity,
    String? medications,
    String? allergies,
    String? chronicConditions,
    String? familyHistory,
    String? lastDoctorVisit,
    bool? hasMedicationsOverride,
    bool? hasAllergiesOverride,
    int? currentStep,
  }) =>
      ConsultationFormState(
        name: name ?? this.name,
        age: age ?? this.age,
        sex: sex ?? this.sex,
        weight: weight ?? this.weight,
        height: height ?? this.height,
        symptomsText: symptomsText ?? this.symptomsText,
        selectedSymptoms: selectedSymptoms ?? this.selectedSymptoms,
        duration: duration ?? this.duration,
        intensity: intensity ?? this.intensity,
        medications: medications ?? this.medications,
        allergies: allergies ?? this.allergies,
        chronicConditions: chronicConditions ?? this.chronicConditions,
        familyHistory: familyHistory ?? this.familyHistory,
        lastDoctorVisit: lastDoctorVisit ?? this.lastDoctorVisit,
        hasMedicationsOverride: hasMedicationsOverride ?? this.hasMedicationsOverride,
        hasAllergiesOverride: hasAllergiesOverride ?? this.hasAllergiesOverride,
        currentStep: currentStep ?? this.currentStep,
      );

  ConsultationFormData toFormData() => ConsultationFormData(
        name: name,
        age: int.tryParse(age) ?? 0,
        sex: sex,
        weight: double.tryParse(weight),
        height: double.tryParse(height),
        symptomsText: symptomsText,
        selectedSymptoms: selectedSymptoms,
        duration: duration,
        intensity: intensity.round(),
        medications: hasMedicationsOverride ? medications : '',
        allergies: hasAllergiesOverride ? allergies : '',
        chronicConditions: chronicConditions,
        familyHistory: familyHistory,
        lastDoctorVisit: lastDoctorVisit,
      );

  // ── BACKWARD COMPAT getters (old result_screen.dart) ─────────────────────
  List<String> get symptomsChips => selectedSymptoms;
  bool get hasMedications => hasMedicationsOverride;
  bool get hasAllergies => hasAllergiesOverride;
  String get selectedSymptomsText => symptomsText;
}

class ConsultationFormNotifier extends StateNotifier<ConsultationFormState> {
  ConsultationFormNotifier() : super(const ConsultationFormState());

  void update({
    String? name,
    String? age,
    String? sex,
    String? weight,
    String? height,
    String? symptomsText,
    List<String>? selectedSymptoms,
    String? duration,
    double? intensity,
    String? medications,
    String? allergies,
    String? chronicConditions,
    String? familyHistory,
    String? lastDoctorVisit,
    bool? hasMedicationsOverride,
    bool? hasAllergiesOverride,
  }) {
    state = state.copyWith(
      name: name,
      age: age,
      sex: sex,
      weight: weight,
      height: height,
      symptomsText: symptomsText,
      selectedSymptoms: selectedSymptoms,
      duration: duration,
      intensity: intensity,
      medications: medications,
      allergies: allergies,
      chronicConditions: chronicConditions,
      familyHistory: familyHistory,
      lastDoctorVisit: lastDoctorVisit,
      hasMedicationsOverride: hasMedicationsOverride,
      hasAllergiesOverride: hasAllergiesOverride,
    );
  }

  void toggleSymptom(String s) {
    final list = List<String>.from(state.selectedSymptoms);
    if (list.contains(s)) {
      list.remove(s);
    } else {
      list.add(s);
    }
    state = state.copyWith(selectedSymptoms: list);
  }

  void nextStep() =>
      state = state.copyWith(currentStep: (state.currentStep + 1).clamp(0, 3));
  void prevStep() =>
      state = state.copyWith(currentStep: (state.currentStep - 1).clamp(0, 3));
  void goToStep(int step) =>
      state = state.copyWith(currentStep: step.clamp(0, 3));

  bool validateStep1() =>
      state.name.trim().isNotEmpty && state.age.trim().isNotEmpty;

  bool validateStep2() => state.symptomsText.trim().length >= 10;

  void reset() => state = const ConsultationFormState();

  // ── BACKWARD COMPAT methods (old consultation_form_screen.dart) ───────────
  /// Old code called notifier.updateField(name: v, age: v, ...)
  /// Same signature as update() plus ignored booleans.
  void updateField({
    String? name,
    String? age,
    String? sex,
    String? weight,
    String? height,
    String? symptomsText,
    List<String>? selectedSymptoms,
    String? duration,
    double? intensity,
    String? medications,
    String? allergies,
    String? chronicConditions,
    String? familyHistory,
    String? lastDoctorVisit,
    bool? hasMedications,  // now mapped
    bool? hasAllergies,    // now mapped
  }) => update(
        name: name,
        age: age,
        sex: sex,
        weight: weight,
        height: height,
        symptomsText: symptomsText,
        selectedSymptoms: selectedSymptoms,
        duration: duration,
        intensity: intensity,
        medications: medications,
        allergies: allergies,
        chronicConditions: chronicConditions,
        familyHistory: familyHistory,
        lastDoctorVisit: lastDoctorVisit,
        hasMedicationsOverride: hasMedications,
        hasAllergiesOverride: hasAllergies,
      );

  /// Old code called toggleChip instead of toggleSymptom.
  void toggleChip(String chip) => toggleSymptom(chip);

  /// Old code used setSelectedChips.
  void setSelectedChips(List<String> chips) =>
      state = state.copyWith(selectedSymptoms: chips);

  /// Save result to Cloud Firestore
  Future<void> saveResult(DiagnosisResult result) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    final f = state.toFormData();
    
    final newConsultation = ConsultationModel(
      id: '', // Generated by Firestore
      userId: user.uid,
      createdAt: DateTime.now().toUtc().toIso8601String(),
      patientName: f.name,
      patientAge: f.age,
      patientSex: f.sex,
      patientWeight: f.weight,
      patientHeight: f.height,
      symptomsText: f.symptomsText,
      symptomsChips: f.selectedSymptoms,
      duration: f.duration,
      intensity: f.intensity,
      medications: f.medications.isEmpty ? null : f.medications,
      allergies: f.allergies.isEmpty ? null : f.allergies,
      chronicConditions: f.chronicConditions.isEmpty ? null : f.chronicConditions,
      resultJson: jsonEncode(result.toJson()),
      urgencyLevel: result.urgencyLevel,
    );

    await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('consultations')
        .add(newConsultation.toJson());
  }
}

final consultationFormProvider = StateNotifierProvider<
    ConsultationFormNotifier, ConsultationFormState>((ref) {
  return ConsultationFormNotifier();
});
