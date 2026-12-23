import '../models/movie.dart';

enum DurationFilter {
  all('Toutes durées'),
  short('Moins de 100 min'),
  medium('100 à 120 min'),
  long('Plus de 120 min');

  final String label;
  const DurationFilter(this.label);

  bool matches(Movie m) {
    switch (this) {
      case DurationFilter.all:
        return true;
      case DurationFilter.short:
        return m.durationMinutes < 100;
      case DurationFilter.medium:
        return m.durationMinutes >= 100 && m.durationMinutes <= 120;
      case DurationFilter.long:
        return m.durationMinutes > 120;
    }
  }
}

enum YearFilter {
  all('Toutes années'),
  before2000('Avant 2000'),
  from2000to2014('2000 à 2014'),
  from2015('2015 et après');

  final String label;
  const YearFilter(this.label);

  bool matches(Movie m) {
    switch (this) {
      case YearFilter.all:
        return true;
      case YearFilter.before2000:
        return m.year < 2000;
      case YearFilter.from2000to2014:
        return m.year >= 2000 && m.year <= 2014;
      case YearFilter.from2015:
        return m.year >= 2015;
    }
  }
}

enum SortOption {
  titleAsc('Titre (A → Z)'),
  yearDesc('Année (récent d\'abord)'),
  yearAsc('Année (ancien d\'abord)'),
  durationAsc('Durée (court d\'abord)'),
  durationDesc('Durée (long d\'abord)');

  final String label;
  const SortOption(this.label);

  int compare(Movie a, Movie b) {
    switch (this) {
      case SortOption.titleAsc:
        return a.title.compareTo(b.title);
      case SortOption.yearDesc:
        return b.year.compareTo(a.year);
      case SortOption.yearAsc:
        return a.year.compareTo(b.year);
      case SortOption.durationAsc:
        return a.durationMinutes.compareTo(b.durationMinutes);
      case SortOption.durationDesc:
        return b.durationMinutes.compareTo(a.durationMinutes);
    }
  }
}

String normalizeText(String input) {
  const from = 'àâäáãçéèêëíìîïñóòôöõúùûüýÿœ';
  const to = 'aaaaaceeeeiiiinooooouuuuyyo';
  final lower = input.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    final index = from.indexOf(ch);
    buffer.write(index >= 0 ? to[index] : ch);
  }
  return buffer.toString();
}

List<Movie> filterMovies(
  List<Movie> catalog, {
  String query = '',
  String? genre,
  DurationFilter duration = DurationFilter.all,
  YearFilter year = YearFilter.all,
  SortOption sort = SortOption.titleAsc,
}) {
  final q = normalizeText(query);
  final result = catalog.where((m) {
    final matchesQuery =
        q.isEmpty ||
        normalizeText(m.title).contains(q) ||
        m.genres.any((g) => normalizeText(g).contains(q));
    final matchesGenre = genre == null || m.genres.contains(genre);
    return matchesQuery &&
        matchesGenre &&
        duration.matches(m) &&
        year.matches(m);
  }).toList()..sort(sort.compare);
  return result;
}
