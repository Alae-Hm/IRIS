class Movie {
  final String id;
  final String title;
  final String? tagline; // <-- Ajout de la Tagline
  final List<String> genres;
  final int year;
  final int durationMinutes;
  final double? imdbRating;
  final String? language;
  final String synopsis;
  final String posterAsset;
  final List<CastMember> cast; // <-- Modifié pour inclure acteur et rôle
  final String? screenwriter;
  final String? director;
  final String? producer;
  final String? cinematographer;
  final String? originCountry;
  final String? productionCompany;
  final String? trailerAsset;
  final List<String> galleryAssets;
  final ParentalGuide? parentalGuide;
  final List<String> awards;

  const Movie({
    required this.id,
    required this.title,
    this.tagline,
    required this.genres,
    required this.year,
    required this.durationMinutes,
    required this.synopsis,
    required this.posterAsset,
    this.imdbRating,
    this.language,
    this.cast = const [],
    this.screenwriter,
    this.director,
    this.producer,
    this.cinematographer,
    this.originCountry,
    this.productionCompany,
    this.trailerAsset,
    this.galleryAssets = const [],
    this.parentalGuide,
    this.awards = const [],
  });

  String get durationLabel {
    final h = durationMinutes ~/ 60;
    final m = durationMinutes % 60;
    return '$h h ${m.toString().padLeft(2, '0')}';
  }

  String get genresLabel => genres.join(' • ');

  factory Movie.fromMap(Map<String, dynamic> map) {
    return Movie(
      id: map['id'] as String,
      title: map['title'] as String,
      tagline: map['tagline'] as String?,
      genres: List<String>.from(map['genres'] as List),
      year: map['year'] as int,
      durationMinutes: map['durationMinutes'] as int,
      imdbRating: (map['imdbRating'] as num?)?.toDouble(),
      language: map['language'] as String?,
      synopsis: map['synopsis'] as String,
      posterAsset: map['posterAsset'] as String,
      cast: (map['cast'] as List? ?? const [])
          .map(
            (member) => member is String
                ? CastMember(actor: member, role: '')
                : CastMember.fromMap(Map<String, dynamic>.from(member as Map)),
          )
          .toList(),
      screenwriter: map['screenwriter'] as String?,
      director: map['director'] as String?,
      producer: map['producer'] as String?,
      cinematographer: map['cinematographer'] as String?,
      originCountry: map['originCountry'] as String?,
      productionCompany: map['productionCompany'] as String?,
      trailerAsset: map['trailerAsset'] as String?,
      galleryAssets: List<String>.from(
        map['galleryAssets'] as List? ?? const [],
      ),
      parentalGuide: map['parentalGuide'] == null
          ? null
          : ParentalGuide.fromMap(
              Map<String, dynamic>.from(map['parentalGuide'] as Map),
            ),
      awards: List<String>.from(map['awards'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'tagline': tagline,
      'genres': genres,
      'year': year,
      'durationMinutes': durationMinutes,
      'imdbRating': imdbRating,
      'language': language,
      'synopsis': synopsis,
      'posterAsset': posterAsset,
      'cast': cast.map((c) => c.toMap()).toList(),
      'screenwriter': screenwriter,
      'director': director,
      'producer': producer,
      'cinematographer': cinematographer,
      'originCountry': originCountry,
      'productionCompany': productionCompany,
      'trailerAsset': trailerAsset,
      'galleryAssets': galleryAssets,
      'parentalGuide': parentalGuide?.toMap(),
      'awards': awards,
    };
  }
}

// Nouvelle classe pour gérer Acteur + Rôle
class CastMember {
  final String actor;
  final String role;

  const CastMember({required this.actor, required this.role});

  factory CastMember.fromMap(Map<String, dynamic> map) {
    return CastMember(
      actor: map['actor'] as String,
      role: map['role'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {'actor': actor, 'role': role};
}

class ParentalGuide {
  final String rating;
  final String summary;
  final List<ParentalGuideCategory> categories;

  const ParentalGuide({
    required this.rating,
    required this.summary,
    this.categories = const [],
  });

  factory ParentalGuide.fromMap(Map<String, dynamic> map) {
    return ParentalGuide(
      rating: map['rating'] as String,
      summary: map['summary'] as String,
      categories: (map['categories'] as List? ?? const [])
          .map(
            (category) => ParentalGuideCategory.fromMap(
              Map<String, dynamic>.from(category as Map),
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'rating': rating,
    'summary': summary,
    'categories': categories.map((category) => category.toMap()).toList(),
  };
}

class ParentalGuideCategory {
  final String name; // Ex: 'Sex & Nudity', 'Violence & Gore', etc.
  final String severity; // Ex: 'None', 'Mild', 'Moderate', 'Severe'
  final List<String> details;

  const ParentalGuideCategory({
    required this.name,
    required this.severity,
    this.details = const [],
  });

  factory ParentalGuideCategory.fromMap(Map<String, dynamic> map) {
    return ParentalGuideCategory(
      name: map['name'] as String,
      severity: map['severity'] as String,
      details: List<String>.from(map['details'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'severity': severity,
    'details': details,
  };
}
