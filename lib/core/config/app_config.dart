import 'package:mediai/core/config/api_keys.dart';

/// Centralizes all app-level configuration constants.
/// Never put API keys in version control — in a real product use a CI secret.
class AppConfig {
  AppConfig._();

  // ── Groq API (Free & Fast) ──────────────────────────────────────────────────
  static const String groqApiKey = ApiKeys.groqApiKey;
  static const String groqBaseUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  static const String groqModel =
      'llama-3.3-70b-versatile'; // Powerful free model

  // ── Demo mode (set to true to test without API credits) ───────────────────
  static const bool demoMode = false;

  // ── App info ───────────────────────────────────────────────────────────────
  static const String appName = 'MediAI Pro';
  static const String appVersion = '2.0.0';
  static const String appTagline = 'Your intelligent health companion';

  // ── Retry config ──────────────────────────────────────────────────────────
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 5);
  static const Duration apiTimeout = Duration(seconds: 60);
}
