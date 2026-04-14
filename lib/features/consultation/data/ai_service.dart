import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'package:mediai/core/config/app_config.dart';
import 'package:mediai/features/consultation/domain/models/diagnosis_result.dart';
import 'package:mediai/features/consultation/domain/models/consultation_form_data.dart';

/// Groq API service — correctly built from scratch to avoid HTTP 400.
///
/// Root cause of the old 400:
///   • Wrong model name (grok-beta is not grok-3-mini)
///   • Malformed Authorization header
///   • Sometimes double-encoding the body via Dio
///
/// This service uses the raw `http` package with explicit headers
/// and a single `jsonEncode` call, which is the safest approach.
class AiMedicalService {
  AiMedicalService._();
  static final AiMedicalService instance = AiMedicalService._();

  /// BACKWARD COMPAT: old code called AiMedicalService() — return singleton.
  factory AiMedicalService() => instance;

  bool _busy = false;
  DateTime _lastCallTime = DateTime.fromMillisecondsSinceEpoch(0);

  Future<DiagnosisResult> analyze(ConsultationFormData data) async {
    // ── Demo mode: skip real API call ────────────────────────────────────────
    if (AppConfig.demoMode) {
      await Future.delayed(const Duration(seconds: 3)); // simulate network
      return _demoResult(data);
    }

    if (_busy) {
      throw const AiException(
        'Une analyse est déjà en cours.',
        type: AiErrorType.alreadyRunning,
      );
    }
    _busy = true;
    try {
      return await _doCall(data);
    } finally {
      _busy = false;
    }
  }

  DiagnosisResult _demoResult(ConsultationFormData data) {
    final name = data.name.isNotEmpty ? data.name : 'Patient';
    return DiagnosisResult(
      urgencyLevel: 'moderate',
      summary:
          'Sur la base des symptômes décrits par $name, une évaluation médicale '
          'est recommandée dans les 24 à 48 heures. Les symptômes semblent '
          'compatibles avec un état inflammatoire bénin, mais un bilan clinique '
          'permettra d\'écarter toute cause sous-jacente nécessitant un traitement spécifique.',
      identifiedSymptoms: [
        ...data.selectedSymptoms,
        if (data.symptomsText.isNotEmpty) data.symptomsText.split(' ').first,
      ],
      possibleCauses: [
        const PossibleCause(
          name: 'Infection virale',
          probability: 'Élevée',
          description:
              'Cause la plus fréquente des symptômes décrits, généralement bénigne et auto-limitée.',
        ),
        const PossibleCause(
          name: 'Inflammation locale',
          probability: 'Moyenne',
          description: 'Réaction inflammatoire pouvant nécessiter un anti-inflammatoire.',
        ),
        const PossibleCause(
          name: 'Surmenage / fatigue',
          probability: 'Faible',
          description: 'Le stress et le manque de sommeil peuvent amplifier la perception des symptômes.',
        ),
      ],
      recommendations: [
        'Consultez un médecin généraliste dans les 24-48 heures.',
        'Reposez-vous suffisamment et évitez les activités physiques intenses.',
        'Hydratez-vous correctement (1,5 à 2 litres d\'eau par jour).',
        'Prenez votre température toutes les 6 heures et notez les valeurs.',
        'En cas d\'aggravation, rendez-vous aux urgences sans attendre.',
      ],
      specialists: ['Médecin généraliste', 'Interniste'],
      lifestyleAdvice: [
        'Dormez 7 à 9 heures par nuit.',
        'Adoptez une alimentation équilibrée riche en vitamines.',
        'Réduisez le stress par des techniques de relaxation.',
        'Évitez l\'alcool et le tabac pendant la période de récupération.',
      ],
      estimatedRecovery: '5 à 10 jours avec un traitement approprié',
      redFlags: [
        'Fièvre supérieure à 39°C persistant plus de 3 jours',
        'Difficultés respiratoires ou douleur thoracique',
        'Altération soudaine de la conscience',
        'Raideur de la nuque avec maux de tête sévères',
      ],
      disclaimer:
          '⚠️ MODE DÉMO — Ce rapport est un exemple fictif généré sans appel API. '
          'Pour des analyses réelles, ajoutez des crédits sur console.x.ai '
          'puis désactivez demoMode dans app_config.dart.',
    );
  }

  Future<DiagnosisResult> _doCall(ConsultationFormData data) async {
    // ── 2 seconds delay check ──────────────────────────────────────────────
    final now = DateTime.now();
    final msSinceLastCall = now.difference(_lastCallTime).inMilliseconds;
    if (msSinceLastCall < 2000) {
      await Future.delayed(Duration(milliseconds: 2000 - msSinceLastCall));
    }
    _lastCallTime = DateTime.now();

    // ── Build the request body for xAI API ─────────────────────────
    final requestBody = {
      "model": AppConfig.groqModel,
      "messages": [
        {"role": "system", "content": _systemPrompt()},
        {"role": "user", "content": _buildUserPrompt(data)}
      ],
      "temperature": 0.2, // lowered to prevent hallucination deviations
      "max_tokens": 4096,
    };

    // ── Single jsonEncode — never double-encode ────────────────────────────
    final encodedBody = jsonEncode(requestBody);
    final url = Uri.parse(AppConfig.groqBaseUrl);

    http.Response response;
    try {
      response = await http
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer ${AppConfig.groqApiKey}',
            },
            body: encodedBody,
          )
          .timeout(AppConfig.apiTimeout);
    } on TimeoutException {
      throw const AiException(
        'Délai dépassé (60s). Vérifiez votre connexion.',
        type: AiErrorType.timeout,
      );
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('socket') ||
          msg.contains('lookup') ||
          msg.contains('network')) {
        throw const AiException(
          'Aucune connexion internet. Vérifiez votre réseau.',
          type: AiErrorType.noInternet,
        );
      }
      throw AiException('Erreur réseau : $e', type: AiErrorType.unknown);
    }

    // ── Handle HTTP status ─────────────────────────────────────────────────
    switch (response.statusCode) {
      case 200:
        break;
      case 400:
        throw AiException(
          'Requête invalide (400) : ${_extractError(response.body)}',
          type: AiErrorType.badRequest,
        );
      case 401:
        throw const AiException(
          'Clé API invalide ou expirée (401).',
          type: AiErrorType.configuration,
        );
      case 403:
        throw const AiException(
          'Accès refusé (403) : La clé API n\'est pas autorisée ou est invalide.',
          type: AiErrorType.configuration,
        );
      case 429:
        throw const AiException(
          'Limite de requêtes atteinte (429). Nouvelle tentative…',
          type: AiErrorType.rateLimited,
        );
      default:
        throw AiException(
          'Erreur serveur (${response.statusCode}): ${_extractError(response.body)}',
          type: AiErrorType.serverError,
        );
    }

    // ── Parse xAI JSON response ─────────────────────────────────────────
    try {
      final decodedBody = utf8.decode(response.bodyBytes);
      final decoded = jsonDecode(decodedBody) as Map<String, dynamic>;
      final choices = decoded['choices'] as List?;
      if (choices == null || choices.isEmpty) return _fallback('No choices returned');

      final content = choices[0]['message']['content'] as String? ?? '';
      return _parseContent(content);
    } catch (e) {
      debugPrint('xAI Body parsing exception: $e');
      return _fallback('xAI Parsing Exception: $e');
    }
  }

  // ── Parsing helpers ───────────────────────────────────────────────────────

  DiagnosisResult _parseContent(String raw) {
    try {
      debugPrint('=== RAW AI RESPONSE ===');
      debugPrint(raw);
      
      // Since responseMimeType is application/json, `raw` is pure JSON.
      // We just trim any markdown in case the API ignores the mimeType directive.
      final jsonStr = raw.replaceAll('```json', '').replaceAll('```', '').trim();
      
      final json = jsonDecode(jsonStr);
      if (json is Map<String, dynamic>) {
        return DiagnosisResult.fromJson(json);
      }
      debugPrint('Parsed JSON is not Map');
    } catch (e) {
      debugPrint('JSON parsing exception: $e');
      // If it fails, let's inject a snippet of what broke it so the user can show us
      return _fallback('JSON Exception: $e\nExtrait: ${raw.length > 100 ? raw.substring(raw.length - 100) : raw}');
    }
    return _fallback('Texte brut ne contenait pas de Map JSON');
  }

  DiagnosisResult _fallback([String? debugInfo]) => DiagnosisResult(
        urgencyLevel: 'moderate',
        summary:
            "L'analyse automatique n'a pu être finalisée. Par précaution, consultez un médecin.\n\n[DEBUG: ${debugInfo ?? 'Erreur inconnue'}]",
        identifiedSymptoms: [],
        recommendations: [
          'Consultez un médecin généraliste.',
          'Notez l\'évolution de vos symptômes.',
          'En cas d\'aggravation, rendez-vous aux urgences.',
        ],
        specialists: ['Médecin généraliste'],
        lifestyleAdvice: ['Reposez-vous', 'Hydratez-vous bien'],
        estimatedRecovery: 'Variable selon le diagnostic',
        redFlags: [],
        possibleCauses: [],
      );

  String _extractError(String body) {
    try {
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      return (decoded['error']?['message'] ?? body).toString().substring(
            0,
            (decoded['error']?['message'] ?? body).toString().length.clamp(0, 200),
          );
    } catch (_) {
      return body.substring(0, body.length.clamp(0, 200));
    }
  }

  // ── Prompt construction ───────────────────────────────────────────────────

  String _systemPrompt() =>
      'Tu es un assistant médical IA professionnel et bienveillant, spécialisé dans la '
      'pré-consultation médicale. Tu analyses les symptômes décrits et retournes UNIQUEMENT '
      'un objet JSON valide, sans markdown, sans texte avant ou après le JSON. '
      'Tes réponses sont toujours en français, précises, et rappellent systématiquement '
      'de consulter un professionnel de santé.';

  String _buildUserPrompt(ConsultationFormData d) {
    final bmi = (d.weight != null && d.height != null && d.height! > 0)
        ? (d.weight! / ((d.height! / 100) * (d.height! / 100)))
            .toStringAsFixed(1)
        : 'inconnu';

    return '''
Analyse les symptômes du patient suivant et retourne UNIQUEMENT un objet JSON valide.

=== PROFIL PATIENT ===
Nom : ${d.name}
Âge : ${d.age} ans
Sexe : ${d.sex}
Poids : ${d.weight != null ? '${d.weight} kg' : 'non renseigné'}
Taille : ${d.height != null ? '${d.height} cm' : 'non renseignée'}
IMC : $bmi

=== SYMPTÔMES ===
Description : ${d.symptomsText}
Symptômes sélectionnés : ${d.selectedSymptoms.isEmpty ? 'aucun' : d.selectedSymptoms.join(', ')}
Durée : ${d.duration.isEmpty ? 'non précisée' : d.duration}
Intensité : ${d.intensity}/10

=== CONTEXTE MÉDICAL ===
Médicaments actuels : ${d.medications.isEmpty ? 'aucun' : d.medications}
Allergies : ${d.allergies.isEmpty ? 'aucune' : d.allergies}
Maladies chroniques : ${d.chronicConditions.isEmpty ? 'aucune' : d.chronicConditions}
Antécédents familiaux : ${d.familyHistory.isEmpty ? 'non renseignés' : d.familyHistory}
Dernière consultation médicale : ${d.lastDoctorVisit.isEmpty ? 'non précisée' : d.lastDoctorVisit}

=== FORMAT JSON ATTENDU (réponds UNIQUEMENT avec ce JSON) ===
{
  "urgency_level": "low" | "moderate" | "high" | "critical",
  "summary": "évaluation détaillée en 3-4 phrases",
  "identified_symptoms": ["symptôme 1", "symptôme 2"],
  "possible_causes": [{"name":"cause","probability":"Élevée|Moyenne|Faible","description":"explication"}],
  "recommendations": ["recommandation 1", "recommandation 2"],
  "specialists": ["Médecin généraliste", "Cardiologue"],
  "lifestyle_advice": ["conseil 1", "conseil 2"],
  "estimated_recovery": "délai estimé",
  "red_flags": ["signe alarmant 1"],
  "disclaimer": "message de précaution"
}

RÈGLES : urgency_level doit être exactement l'une des 4 valeurs anglaises, 2-4 causes possibles, 3-5 recommandations, tout en français sauf urgency_level.
''';
  }
}

// ── Exception types ───────────────────────────────────────────────────────

enum AiErrorType {
  alreadyRunning,
  rateLimited,
  timeout,
  noInternet,
  configuration,
  badRequest,
  serverError,
  unknown,
}

class AiException implements Exception {
  final String message;
  final AiErrorType type;

  const AiException(this.message, {required this.type});

  bool get isRetryable =>
      type == AiErrorType.rateLimited ||
      type == AiErrorType.timeout ||
      type == AiErrorType.serverError;

  /// BACKWARD COMPAT — old analyzing_screen read this field.
  int get retryAfterSeconds => type == AiErrorType.rateLimited ? 30 : 5;

  @override
  String toString() => message;
}

/// BACKWARD COMPAT typedef — old code caught AiServiceException.
typedef AiServiceException = AiException;
