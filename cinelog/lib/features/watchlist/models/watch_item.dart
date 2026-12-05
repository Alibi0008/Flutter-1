import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/watchlist/models/watch_status.dart';

/// Personal cinema watchlist entry with derived progress properties (R12, R13).
class WatchItem {
  const WatchItem({
    required this.id,
    required this.showId,
    required this.title,
    required this.posterUrl,
    required this.status,
    required this.episodesWatched,
    required this.totalEpisodes,
    required this.userRating,
    required this.startedAt,
    required this.notes,
  });

  final String id;
  final int showId;
  final String title;
  final String? posterUrl;
  final WatchStatus status;
  final int episodesWatched;
  final int totalEpisodes;
  final int userRating;
  final DateTime startedAt;
  final String notes;

  double get progressPercent {
    if (totalEpisodes <= 0) {
      return status == WatchStatus.completed ? 1.0 : 0.0;
    }
    return (episodesWatched / totalEpisodes).clamp(0.0, 1.0);
  }

  bool get isCompleted =>
      status == WatchStatus.completed ||
      (totalEpisodes > 0 && episodesWatched >= totalEpisodes);

  WatchItem copyWith({
    String? id,
    int? showId,
    String? title,
    String? posterUrl,
    WatchStatus? status,
    int? episodesWatched,
    int? totalEpisodes,
    int? userRating,
    DateTime? startedAt,
    String? notes,
  }) {
    return WatchItem(
      id: id ?? this.id,
      showId: showId ?? this.showId,
      title: title ?? this.title,
      posterUrl: posterUrl ?? this.posterUrl,
      status: status ?? this.status,
      episodesWatched: episodesWatched ?? this.episodesWatched,
      totalEpisodes: totalEpisodes ?? this.totalEpisodes,
      userRating: userRating ?? this.userRating,
      startedAt: startedAt ?? this.startedAt,
      notes: notes ?? this.notes,
    );
  }

  factory WatchItem.fromJson(Map<String, dynamic> json) {
    final idRaw = json['id'];
    if (idRaw == null || idRaw.toString().trim().isEmpty) {
      throw const BadResponseException(
        'Missing watch item id',
        resource: 'watchItems',
        field: 'id',
      );
    }
    final titleRaw = json['title'];
    if (titleRaw is! String || titleRaw.trim().isEmpty) {
      throw const BadResponseException(
        'Missing or invalid watch item title',
        resource: 'watchItems',
        field: 'title',
      );
    }
    final showIdRaw = json['showId'];
    final parsedShowId = _parseInt(showIdRaw, field: 'showId');
    final watched = _parseInt(
      json['episodesWatched'] ?? 0,
      field: 'episodesWatched',
    );
    final total = _parseInt(json['totalEpisodes'] ?? 0, field: 'totalEpisodes');
    final rating = _parseInt(json['userRating'] ?? 0, field: 'userRating');
    final startedRaw = json['startedAt'];
    final parsedDate = startedRaw is String
        ? (DateTime.tryParse(startedRaw) ?? DateTime.now().toUtc())
        : DateTime.now().toUtc();

    return WatchItem(
      id: idRaw.toString(),
      showId: parsedShowId,
      title: titleRaw.trim(),
      posterUrl: json['posterUrl'] as String?,
      status: WatchStatus.fromWire(json['status'] as String?),
      episodesWatched: watched.clamp(0, 9999),
      totalEpisodes: total.clamp(0, 9999),
      userRating: rating.clamp(0, 10),
      startedAt: parsedDate,
      notes: (json['notes'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'showId': showId,
      'title': title,
      'posterUrl': posterUrl,
      'status': status.wireValue,
      'episodesWatched': episodesWatched,
      'totalEpisodes': totalEpisodes,
      'userRating': userRating,
      'startedAt': startedAt.toUtc().toIso8601String(),
      'notes': notes,
    };
  }

  static int _parseInt(dynamic raw, {required String field}) {
    if (raw is int) {
      return raw;
    }
    if (raw is num) {
      return raw.toInt();
    }
    if (raw is String) {
      final parsed = int.tryParse(raw);
      if (parsed != null) {
        return parsed;
      }
    }
    throw BadResponseException(
      'Invalid integer for $field',
      resource: 'watchItems',
      field: field,
    );
  }
}
