abstract final class FormValidators {
  static final _emailPattern = RegExp(
    r"^[A-Z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[A-Z0-9!#$%&'*+/=?^_`{|}~-]+)*@(?:[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?\.)+[A-Z]{2,63}$",
    caseSensitive: false,
  );
  static final _namePattern = RegExp(
    r"^[\p{L}\p{M}]+(?:[ '\u2019-][\p{L}\p{M}]+)*$",
    unicode: true,
  );

  static String? email(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return 'Veuillez saisir votre adresse e-mail.';
    if (normalized.length > 254 || !_emailPattern.hasMatch(normalized)) {
      return 'Saisissez une adresse e-mail valide.';
    }

    final localPart = normalized.split('@').first;
    if (localPart.length > 64) {
      return 'La partie avant @ ne peut pas dépasser 64 caractères.';
    }
    return null;
  }

  static String? name(String? value) {
    final normalized = value?.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';
    if (normalized.isEmpty) return 'Veuillez saisir votre nom.';
    if (normalized.length < 2) {
      return 'Le nom doit contenir au moins 2 caractères.';
    }
    if (normalized.length > 80) {
      return 'Le nom ne peut pas dépasser 80 caractères.';
    }
    if (!_namePattern.hasMatch(normalized)) {
      return 'Utilisez des lettres, espaces, apostrophes ou traits d’union.';
    }
    return null;
  }

  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez saisir votre mot de passe.';
    }
    if (value.length < 6) {
      return 'Le mot de passe doit contenir 6 caractères minimum.';
    }
    return null;
  }

  static String? strongPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Veuillez saisir un mot de passe.';
    }
    if (value.length < 10) {
      return 'Utilisez au moins 10 caractères.';
    }
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Ajoutez au moins une majuscule.';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Ajoutez au moins une minuscule.';
    }
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Ajoutez au moins un chiffre.';
    }
    if (!RegExp(r'[^A-Za-z0-9\s]').hasMatch(value)) {
      return 'Ajoutez au moins un symbole.';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Veuillez confirmer votre mot de passe.';
    }
    if (value != password) return 'Les mots de passe ne correspondent pas.';
    return null;
  }

  static String? requiredText(
    String? value, {
    required String label,
    int minLength = 1,
    required int maxLength,
  }) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return 'Veuillez renseigner $label.';
    if (normalized.length < minLength) {
      return 'Saisissez au moins $minLength caractères.';
    }
    if (normalized.length > maxLength) {
      return 'Maximum $maxLength caractères.';
    }
    return null;
  }
}
