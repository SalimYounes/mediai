import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mediai/core/config/app_config.dart';

/// AI response from the weight analysis call.
class WeightAiResult {
  final String analysis;
  final List<String> advice;
  final String motivation;
  final String riskLevel; // none | low | moderate | high
  final int recommendedCalories;

  const WeightAiResult({
    required this.analysis,
    required this.advice,
    required this.motivation,
    required this.riskLevel,
    required this.recommendedCalories,
  });

  factory WeightAiResult.fromJson(Map<String, dynamic> json) => WeightAiResult(
        analysis: json['analysis'] as String? ?? '',
        advice: (json['advice'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
        motivation: json['motivation'] as String? ?? '',
        riskLevel: json['risk_level'] as String? ?? 'low',
        recommendedCalories: (json['recommended_calories'] as num?)?.toInt() ?? 2000,
      );
}

class WeightAiService {
  WeightAiService._();
  static final instance = WeightAiService._();
  factory WeightAiService() => instance;

  /// Sends weight history context to Groq and gets structured JSON analysis.
  Future<WeightAiResult> analyzeProgress({
    required double currentWeight,
    required double currentBmi,
    required double? goalWeight,
    required int age,
    required String gender,
    required List<double> last7Weights,
    String? targetDate,
  }) async {
    if (AppConfig.demoMode) {
      await Future.delayed(const Duration(seconds: 1));
      return const WeightAiResult(
        analysis: 'Mode démo : Vos progrès semblent bons. Continuez sur cette lancée !',
        advice: [
          'Privilégiez les protéines à chaque repas.',
          'Marchez 30 minutes par jour.',
          'Dormez au moins 7h par nuit.',
        ],
        motivation: 'Chaque jour est une nouvelle opportunité !',
        riskLevel: 'low',
        recommendedCalories: 1800,
      );
    }

    final trend = last7Weights.isNotEmpty
        ? '${last7Weights.first.toStringAsFixed(1)} → ${last7Weights.last.toStringAsFixed(1)} kg (7 derniers jours)'
        : 'Pas encore de données';

    final prompt = '''
Tu es un nutritionniste et coach santé IA. Analyse les données de suivi de poids ci-dessous et réponds UNIQUEMENT en JSON valide, sans markdown, sans texte supplémentaire.

Données patient :
- Âge : $age ans
- Sexe : $gender
- Poids actuel : $currentWeight kg
- IMC actuel : ${currentBmi.toStringAsFixed(1)}
- Objectif de poids : ${goalWeight != null ? '$goalWeight kg' : 'non défini'}
- Date cible : ${targetDate ?? 'non définie'}
- Tendance 7j : $trend

Réponds avec exactement ce schéma JSON :
{
  "analysis": "<paragraphe d'évaluation personnalisée>",
  "advice": ["<conseil 1>", "<conseil 2>", "<conseil 3>"],
  "motivation": "<phrase motivationnelle courte>",
  "risk_level": "<none|low|moderate|high selon l'IMC et la progression>",
  "recommended_calories": <entier représentant l'apport calorique journalier recommandé>
}
''';

    final url = Uri.parse(AppConfig.groqBaseUrl);
    final requestBody = {
      'model': AppConfig.groqModel,
      'messages': [
        {'role': 'user', 'content': prompt},
      ],
      'temperature': 0.4,
      'max_tokens': 800,
    };

    try {
      final response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${AppConfig.groqApiKey}',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(AppConfig.apiTimeout);

      if (response.statusCode != 200) {
        throw Exception('AI API error ${response.statusCode}: ${response.body}');
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final content = decoded['choices'][0]['message']['content'] as String;

      // Strip any accidental markdown code fences
      final cleaned = content
          .replaceAll(RegExp(r'```json\s*'), '')
          .replaceAll(RegExp(r'```\s*'), '')
          .trim();

      final jsonMap = jsonDecode(cleaned) as Map<String, dynamic>;
      return WeightAiResult.fromJson(jsonMap);
    } catch (e) {
      debugPrint('[WeightAiService] Error: $e');
      rethrow;
    }
  }
}
