import 'dart:convert';

class ConsultationModel {
  final String id;
  final String userId;
  final String createdAt;
  final String patientName;
  final int patientAge;
  final String patientSex;
  final double? patientWeight;
  final double? patientHeight;
  final String symptomsText;
  final List<String> symptomsChips;
  final String? duration;
  final int? intensity;
  final String? medications;
  final String? allergies;
  final String? chronicConditions;
  final String resultJson;
  final String urgencyLevel;

  const ConsultationModel({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.patientName,
    required this.patientAge,
    required this.patientSex,
    this.patientWeight,
    this.patientHeight,
    required this.symptomsText,
    required this.symptomsChips,
    this.duration,
    this.intensity,
    this.medications,
    this.allergies,
    this.chronicConditions,
    required this.resultJson,
    required this.urgencyLevel,
  });



  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'createdAt': createdAt,
      'patientName': patientName,
      'patientAge': patientAge,
      'patientSex': patientSex,
      'patientWeight': patientWeight,
      'patientHeight': patientHeight,
      'symptomsText': symptomsText,
      'symptomsChips': symptomsChips,
      'duration': duration,
      'intensity': intensity,
      'medications': medications,
      'allergies': allergies,
      'chronicConditions': chronicConditions,
      'resultJson': resultJson,
      'urgencyLevel': urgencyLevel,
    };
  }

  factory ConsultationModel.fromJson(Map<String, dynamic> json, String docId) {
    List<String> chips;
    try {
      if (json['symptomsChipsJson'] != null) {
         // Retro-compat for parsing strings if it came from Drift string backup? Not needed if fully native.
         chips = List<String>.from(jsonDecode(json['symptomsChipsJson'] as String));
      } else {
         chips = List<String>.from(json['symptomsChips'] ?? []);
      }
    } catch (_) {
      chips = [];
    }

    return ConsultationModel(
      id: docId,
      userId: json['userId'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? DateTime.now().toIso8601String(),
      patientName: json['patientName'] as String? ?? '',
      patientAge: json['patientAge'] as int? ?? 0,
      patientSex: json['patientSex'] as String? ?? '',
      patientWeight: (json['patientWeight'] as num?)?.toDouble(),
      patientHeight: (json['patientHeight'] as num?)?.toDouble(),
      symptomsText: json['symptomsText'] as String? ?? '',
      symptomsChips: chips,
      duration: json['duration'] as String?,
      intensity: json['intensity'] as int?,
      medications: json['medications'] as String?,
      allergies: json['allergies'] as String?,
      chronicConditions: json['chronicConditions'] as String?,
      resultJson: json['resultJson'] as String? ?? '',
      urgencyLevel: json['urgencyLevel'] as String? ?? 'Normal',
    );
  }
}
