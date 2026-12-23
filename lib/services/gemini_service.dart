
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../data/movie_catalog.dart';

class GeminiService {
  static const String baseUrl = String.fromEnvironment(
    'CHATMOOD_API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  Future<Map<String, dynamic>> analyserMessage(
    String message, {
    String historique = '',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/chat'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode({
        'message': message,
        'historique': historique,
        'genres': MovieCatalog.allGenres.toList(),
      }),
    ).timeout(const Duration(seconds: 75));

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur ChatMood : ${response.statusCode}',
      );
    }

    final resultat = jsonDecode(
      utf8.decode(response.bodyBytes),
    );

    if (resultat is! Map<String, dynamic> ||
        resultat['message'] is! String ||
        resultat['humeur'] is! String ||
        resultat['genres'] is! List) {
      throw const FormatException(
        'Réponse ChatMood invalide',
      );
    }

    return resultat;
  }
}
