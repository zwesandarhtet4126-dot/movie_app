class MovieText {
  const MovieText._();

  static String safe(String value, {String fallback = '-'}) {
    final text = value.trim();
    return text.isNotEmpty && text.toUpperCase() != 'N/A' ? text : fallback;
  }

  static String firstGenre(String genre, {String fallback = 'Movie'}) {
    final value = safe(genre, fallback: fallback);
    return value.split(',').first.trim();
  }

  static String typeLabel(String type) {
    switch (type.trim().toLowerCase()) {
      case 'movie':
        return 'Movie';
      case 'series':
        return 'TV Series';
      case 'episode':
        return 'Episode';
      case 'game':
        return 'Game';
      default:
        final value = type.trim();
        if (value.isEmpty || value.toUpperCase() == 'N/A') return 'Movie';
        return value[0].toUpperCase() + value.substring(1);
    }
  }

  static bool hasPoster(String poster) {
    final value = poster.trim();
    return value.isNotEmpty && value.toUpperCase() != 'N/A';
  }

  static String safePosterUrl(String poster) {
    return poster.trim().replaceFirst('http://', 'https://');
  }
}
