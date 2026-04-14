// Represents a possible cause for the patient's symptoms
class PossibleCause {
  final String name;
  final String probability; // "Élevée" | "Moyenne" | "Faible"
  final String description;

  const PossibleCause({
    required this.name,
    required this.probability,
    required this.description,
  });

  factory PossibleCause.fromJson(Map<String, dynamic> j) => PossibleCause(
        name: (j['name'] ?? j['cause'] ?? '').toString(),
        probability: (j['probability'] ?? j['probabilite'] ?? 'Faible').toString(),
        description: (j['description'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'probability': probability,
        'description': description,
      };

  // BACKWARD COMPAT French getters
  String get cause => name;
  String get probabilite => probability;
}

// Full AI diagnosis result
class DiagnosisResult {
  final String urgencyLevel;  // critical | high | moderate | low
  final String summary;
  final List<String> identifiedSymptoms;
  final List<String> recommendations;
  final List<String> specialists;
  final List<String> lifestyleAdvice;
  final String estimatedRecovery;
  final List<String> redFlags;
  final List<PossibleCause> possibleCauses;
  final String disclaimer;

  const DiagnosisResult({
    required this.urgencyLevel,
    required this.summary,
    required this.identifiedSymptoms,
    required this.recommendations,
    required this.specialists,
    required this.lifestyleAdvice,
    required this.estimatedRecovery,
    required this.redFlags,
    required this.possibleCauses,
    this.disclaimer =
        'Cette analyse est générée par une IA et ne constitue pas un diagnostic médical. Consultez toujours un professionnel de santé qualifié.',
  });

  factory DiagnosisResult.fromJson(Map<String, dynamic> j) {
    List<String> strList(dynamic v) =>
        (v as List?)?.map((e) => e.toString()).toList() ?? [];

    return DiagnosisResult(
      urgencyLevel: (j['urgency_level'] ??
              j['urgence'] ??
              j['urgencyLevel'] ??
              'low')
          .toString()
          .toLowerCase(),
      summary: (j['summary'] ?? j['analyse'] ?? '').toString(),
      identifiedSymptoms: strList(
          j['identified_symptoms'] ?? j['identifiedSymptoms'] ?? []),
      recommendations: strList(j['recommendations'] ?? j['recommandations'] ?? []),
      specialists: strList(j['specialists'] ?? j['specialistes'] ?? []),
      lifestyleAdvice:
          strList(j['lifestyle_advice'] ?? j['lifestyleAdvice'] ?? []),
      estimatedRecovery:
          (j['estimated_recovery'] ?? j['estimatedRecovery'] ?? '').toString(),
      redFlags: strList(j['red_flags'] ?? j['redFlags'] ?? []),
      possibleCauses: ((j['possible_causes'] ??
                  j['possibleCauses'] ??
                  j['causes_possibles'] ??
                  []) as List)
          .map((e) => PossibleCause.fromJson(e as Map<String, dynamic>))
          .toList(),
      disclaimer: (j['disclaimer'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'urgency_level': urgencyLevel,
        'summary': summary,
        'identified_symptoms': identifiedSymptoms,
        'recommendations': recommendations,
        'specialists': specialists,
        'lifestyle_advice': lifestyleAdvice,
        'estimated_recovery': estimatedRecovery,
        'red_flags': redFlags,
        'possible_causes': possibleCauses.map((c) => c.toJson()).toList(),
        'disclaimer': disclaimer,
      };
}

