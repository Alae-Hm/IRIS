import 'film_recommande.dart';

class ChatMessage {
  final String texte;
  final bool estUtilisateur;
  final bool estErreur;
  final DateTime date;
  final List<FilmRecommande> films;

  ChatMessage({
    required this.texte,
    required this.estUtilisateur,
    this.estErreur = false,
    this.films = const [],
    DateTime? date,
  }) : date = date ?? DateTime.now();
}
