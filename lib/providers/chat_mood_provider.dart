
import 'package:flutter/foundation.dart';

import '../data/movie_catalog.dart';
import '../models/chat_message.dart';
import '../services/chat_mood_service.dart';
import '../services/gemini_service.dart';

class ChatMoodProvider extends ChangeNotifier {
  ChatMoodProvider({bool forcerModeLocal = false})
      : _forcerModeLocal = forcerModeLocal {
    _modeLocal = forcerModeLocal;

    _messages.add(
      ChatMessage(
        texte:
            'Bienvenue ! Je suis ChatMood, ton assistant cinéma. '
            'Comment te sens-tu aujourd’hui ?',
        estUtilisateur: false,
      ),
    );
  }

  final bool _forcerModeLocal;
  final GeminiService _gemini = GeminiService();
  final ChatMoodService _service = ChatMoodService();
  final List<ChatMessage> _messages = [];

  bool _chargement = false;
  bool _ouvert = false;
  bool _introTerminee = false;
  bool _modeLocal = false;

  String _humeur = '';

  List<ChatMessage> get messages =>
      List.unmodifiable(_messages);

  bool get chargement => _chargement;
  bool get ouvert => _ouvert;
  bool get introTerminee => _introTerminee;
  bool get modeLocal => _modeLocal;
  String get humeur => _humeur;

  void terminerIntroduction() {
    _introTerminee = true;
    notifyListeners();
  }

  void ouvrirFermer() {
    _ouvert = !_ouvert;
    notifyListeners();
  }

  void fermer() {
    _ouvert = false;
    notifyListeners();
  }

  Future<void> envoyerMessage(
    String texte,
    List<String> genresPreferes,
  ) async {
    final trimmed = texte.trim();

    if (trimmed.isEmpty || _chargement) return;

    final historiqueComplet = _messages
        .map(
          (message) =>
              '${message.estUtilisateur ? 'Utilisateur' : 'ChatMood'} : '
              '${message.texte}',
        )
        .join('\n');

    final historique = historiqueComplet.length > 12000
        ? historiqueComplet.substring(
            historiqueComplet.length - 12000,
          )
        : historiqueComplet;

    _messages.add(
      ChatMessage(
        texte: trimmed,
        estUtilisateur: true,
      ),
    );

    _chargement = true;
    notifyListeners();

    try {
      if (_forcerModeLocal) {
        _modeLocal = true;
        _humeur = '';

        _ajouterReponseLocale(
          trimmed,
          genresPreferes,
        );

        return;
      }

      final resultat = await _gemini.analyserMessage(
        trimmed,
        historique: historique,
      );

      final genres = _validGenres(resultat['genres']);

      _humeur = resultat['humeur']?.toString() ?? '';
      _modeLocal = false;

      final reponse =
          resultat['message']?.toString().trim() ?? '';

      _messages.add(
        ChatMessage(
          texte: reponse.isNotEmpty
              ? reponse
              : 'Comment puis-je t’aider à choisir un film ?',
          estUtilisateur: false,
          films: genres.isEmpty
              ? []
              : _service.recommander(
                  genresHumeur: genres,
                  genresPreferes: genresPreferes,
                ),
        ),
      );

    } on Exception catch (error, stackTrace) {
      debugPrint(
        'ChatMood request failed: $error\n$stackTrace',
      );

      _modeLocal = true;
      _humeur = '';

      _ajouterReponseLocale(
        trimmed,
        genresPreferes,
      );

    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  void nouvelleConversation() {
    if (_chargement) return;

    _messages
      ..clear()
      ..add(
        ChatMessage(
          texte: 'Bonjour ! Quelle est ton humeur aujourd’hui ?',
          estUtilisateur: false,
        ),
      );

    _humeur = '';
    _modeLocal = _forcerModeLocal;

    notifyListeners();
  }

  void _ajouterReponseLocale(
    String texte,
    List<String> genresPreferes,
  ) {
    final genres = _service.detecterGenres(texte);

    final films = _service.recommander(
      genresHumeur: genres,
      genresPreferes: genresPreferes,
    );

    _messages.add(
      ChatMessage(
        texte: films.isNotEmpty
            ? 'Je te propose ces films selon tes envies.'
            : 'Quel genre de film aimerais-tu regarder ?',
        estUtilisateur: false,
        films: films,
      ),
    );
  }

  List<String> _validGenres(Object? value) {
    if (value is! List) {
      throw const FormatException(
        'Les genres renvoyés par ChatMood sont invalides.',
      );
    }

    return value
        .whereType<String>()
        .where(MovieCatalog.allGenres.contains)
        .toSet()
        .toList();
  }
}
