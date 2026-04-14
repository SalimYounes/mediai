import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mediai/features/consultation/data/ai_service.dart';

class AppErrorMessages {
  static String getMessage(dynamic e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-credential':
        case 'wrong-password':
          return 'Votre mot de passe est incorrect. Veuillez réessayer.';
        case 'user-not-found':
          return 'Aucun compte trouvé avec cet email. Vérifiez votre adresse ou créez un compte.';
        case 'email-already-in-use':
          return 'Cette adresse email est déjà utilisée. Connectez-vous ou utilisez une autre adresse.';
        case 'weak-password':
          return 'Votre mot de passe est trop faible. Utilisez au moins 8 caractères avec une majuscule et un chiffre.';
        case 'invalid-email':
          return 'L\'adresse email saisie est invalide. Vérifiez le format.';
        case 'too-many-requests':
          return 'Trop de tentatives échouées. Votre compte est temporairement bloqué. Réessayez dans quelques minutes.';
        case 'network-request-failed':
          return 'Pas de connexion internet. Vérifiez votre réseau et réessayez.';
        case 'user-disabled':
          return 'Ce compte a été désactivé. Contactez le support.';
        default:
          return 'Une erreur inattendue est survenue: ${e.code}';
      }
    } else if (e is AiException) {
      switch (e.type) {
        case AiErrorType.rateLimited:
          return 'Le service est momentanément occupé. Veuillez patienter 30 secondes et réessayer.'; // mapped to 429
        case AiErrorType.timeout:
          return 'La connexion a pris trop de temps. Vérifiez votre internet et réessayez.';
        case AiErrorType.noInternet:
          return 'Pas de connexion internet. Vérifiez votre réseau.';
        case AiErrorType.configuration:
          // In ai_service.dart we map 401 and 403 to configuration. 
          // Assuming 403 is "Accès refusé" and 401 is "Clé API invalide."
          if (e.message.contains('403')) {
            return 'Accès refusé au service IA. Vérifiez votre connexion internet.';
          } else {
            return 'Clé API invalide. Contactez l\'administrateur.';
          }
        case AiErrorType.badRequest:
          return 'Erreur de saisie. Vérifiez vos données.';
        case AiErrorType.serverError:
          return 'Erreur serveur. Le service IA est temporairement indisponible. Réessayez plus tard.'; // mapped to 500
        case AiErrorType.alreadyRunning:
          return 'Une analyse est déjà en cours.';
        default:
          return 'Erreur serveur. Le service IA est temporairement indisponible. Réessayez plus tard.';
      }
    } else if (e is TimeoutException) {
      return 'La connexion a pris trop de temps. Vérifiez votre internet et réessayez.';
    }

    // Default fallback
    final stringVal = e.toString().toLowerCase();
    if (stringVal.contains('network') || stringVal.contains('socket') || stringVal.contains('connexion')) {
      return 'Pas de connexion internet. Vérifiez votre réseau et réessayez.';
    }
    return 'Une erreur inattendue est survenue.';
  }
}
