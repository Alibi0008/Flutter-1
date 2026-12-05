import 'package:cinelog/core/api/api_exception.dart';

/// Domain model for a TV series / cinema title from TVMaze API v1 (R12, R13).
class ShowItem {
  const ShowItem({
    required this.id,
    required this.name,
    required this.summary,
    required this.rating,
    required this.premiered,
    required this.ended,
    required this.runtime,
    required this.status,
    required this.network,
    required this.genres,
    required this.posterMedium,
    required this.posterOriginal,
    required this.officialSite,
    required this.tvmazeUrl,
  });

  final int id;
  final String name;
  final String summary;
  final double? rating;
  final String? premiered;
  final String? ended;
  final int? runtime;
  final String status;
  final String? network;
  final List<String> genres;
  final String? posterMedium;
  final String? posterOriginal;
  final String? officialSite;
  final String tvmazeUrl;

  String get yearLabel {
    final p = premiered;
    if (p == null || p.length < 4) {
      return 'TBA';
    }
    return p.substring(0, 4);
  }

  String get ratingLabel {
    final score = rating;
    return score == null ? 'NR' : score.toStringAsFixed(1);
  }

  String get primaryGenre => genres.isEmpty ? 'Series' : genres.first;

  factory ShowItem.fromJson(Map<String, dynamic> json) {
    final idRaw = json['id'];
    if (idRaw is! int) {
      throw const BadResponseException(
        'Missing or invalid show id',
        resource: 'shows',
        field: 'id',
      );
    }
    final nameRaw = json['name'];
    if (nameRaw is! String || nameRaw.trim().isEmpty) {
      throw const BadResponseException(
        'Missing or invalid show name',
        resource: 'shows',
        field: 'name',
      );
    }

    final ratingMap = json['rating'];
    double? parsedRating;
    if (ratingMap is Map<String, dynamic>) {
      final avg = ratingMap['average'];
      if (avg is num) {
        parsedRating = avg.toDouble();
      }
    }

    final imageMap = json['image'];
    String? medium;
    String? original;
    if (imageMap is Map<String, dynamic>) {
      medium = imageMap['medium'] as String?;
      original = imageMap['original'] as String?;
    }

    final networkMap = json['network'] ?? json['webChannel'];
    String? networkName;
    if (networkMap is Map<String, dynamic>) {
      networkName = networkMap['name'] as String?;
    }

    final rawGenres = json['genres'];
    final parsedGenres = rawGenres is List
        ? rawGenres.whereType<String>().toList(growable: false)
        : const <String>[];

    final runtimeRaw = json['runtime'] ?? json['averageRuntime'];
    final parsedRuntime = runtimeRaw is int ? runtimeRaw : null;

    return ShowItem(
      id: idRaw,
      name: nameRaw.trim(),
      summary: _stripHtml(json['summary'] as String?),
      rating: parsedRating,
      premiered: json['premiered'] as String?,
      ended: json['ended'] as String?,
      runtime: parsedRuntime,
      status: (json['status'] as String?) ?? 'Unknown',
      network: networkName,
      genres: parsedGenres,
      posterMedium: medium,
      posterOriginal: original ?? medium,
      officialSite: json['officialSite'] as String?,
      tvmazeUrl:
          (json['url'] as String?) ?? 'https://www.tvmaze.com/shows/$idRaw',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'summary': summary,
      'rating': <String, dynamic>{'average': rating},
      'premiered': premiered,
      'ended': ended,
      'runtime': runtime,
      'status': status,
      'network': network == null ? null : <String, dynamic>{'name': network},
      'genres': genres,
      'image': <String, dynamic>{
        'medium': posterMedium,
        'original': posterOriginal,
      },
      'officialSite': officialSite,
      'url': tvmazeUrl,
    };
  }

  static String _stripHtml(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return 'No synopsis available yet.';
    }
    return raw
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .trim();
  }
}
