class Validators {
  Validators._();

  static String? required(String? value, {String? defaultMsg}) {
    if (value == null || value.trim().isEmpty) {
      if (defaultMsg != null) return defaultMsg;
      return 'Ce champ est obligatoire';
    }
    return null;
  }

  static String? age(String? value) {
    if (value == null || value.trim().isEmpty) return 'Veuillez saisir un âge valide.';
    final n = int.tryParse(value.trim());
    if (n == null || n < 1 || n > 130) return 'Veuillez saisir un âge valide.';
    return null;
  }

  static String? minLength(String? value, int min,
      {String label = 'Ce champ'}) {
    if (value == null || value.trim().length < min) {
      return '$label doit contenir au moins $min caractères';
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Veuillez saisir votre adresse email.';
    final re = RegExp(r'^[\w.-]+@[\w.-]+\.\w{2,}$');
    if (!re.hasMatch(value.trim())) return 'L\'adresse email saisie est invalide. Vérifiez le format.';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Veuillez saisir votre mot de passe.';
    if (value.length < 6) return 'Votre mot de passe est trop faible. Utilisez au moins 8 caractères avec une majuscule et un chiffre.';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return null; // optional
    final re = RegExp(r'^\+?[\d\s\-]{7,15}$');
    if (!re.hasMatch(value.trim())) return 'Numéro invalide';
    return null;
  }

}
