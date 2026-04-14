import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mediai/core/config/app_config.dart';
import 'package:mediai/features/chat/domain/models/chat_message.dart';

class ChatService {
  ChatService._();
  static final instance = ChatService._();
  factory ChatService() => instance;

  Future<String> sendMessage(List<ChatMessage> history, String newMessage) async {
    if (AppConfig.demoMode) {
      await Future.delayed(const Duration(seconds: 1));
      return "⚠️ MODE DÉMO : Je suis le Dr. MediAI (Mode simulation). M'entendez-vous ?";
    }

    final url = Uri.parse(AppConfig.groqBaseUrl);

    final messages = <Map<String, dynamic>>[];
    messages.add({
      "role": "system",
      "content": "Tu es le Dr. MediAI, un assistant médical IA bienveillant, chaleureux et professionnel. Tu aides les utilisateurs à comprendre leurs soucis de santé, tu donnes des conseils généraux, et tu recommandes TOUJOURS de consulter un vrai médecin pour les problèmes sérieux. Réponds toujours dans la langue de l'utilisateur."
    });

    for (var msg in history) {
      if (msg.role != 'user' && msg.role != 'model') continue;
      final role = msg.role == 'model' ? 'assistant' : 'user';
      messages.add({
        "role": role,
        "content": msg.text
      });
    }
    messages.add({
      "role": "user",
      "content": newMessage
    });

    final requestBody = {
      "model": AppConfig.groqModel,
      "messages": messages,
      "temperature": 0.4,
      "max_tokens": 1000,
    };

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${AppConfig.groqApiKey}',
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode != 200) {
        debugPrint('=== API ERROR ===');
        debugPrint('Status Code: ${response.statusCode}');
        debugPrint('Response Body: ${response.body}');
        // Extract specific error if possible to bubble up
        String errorMsg = "Erreur du serveur";
        try {
          final errorJson = jsonDecode(response.body);
          if (errorJson['error'] != null && errorJson['error']['message'] != null) {
            errorMsg = errorJson['error']['message'];
          }
        } catch (_) {}
        throw Exception('Erreur API (${response.statusCode}): $errorMsg');
      }

      final decoded = jsonDecode(response.body);
      final choices = decoded['choices'] as List?;
      if (choices == null || choices.isEmpty) {
        debugPrint('xAI API: No choices in response.');
        return "Désolé, je n'ai pas pu générer une réponse.";
      }
      
      final content = choices[0]['message']['content'] as String?;
      if (content == null || content.isEmpty) {
        debugPrint('xAI API: Message content empty.');
        return "Désolé, je n'ai pas de réponse.";
      }

      return content;
    } catch (e) {
      debugPrint('=== CHAT API CALL PRE-EXCEPTION ===');
      debugPrint('Exception thrown: $e');
      rethrow; // Pass up to the provider to show the "Erreur connexion"
    }
  }
}
