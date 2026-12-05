import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/catalogue/data/show_repository.dart';
import 'package:cinelog/features/catalogue/models/cast_member.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/catalogue/models/show_page.dart';

/// Deterministic offline cinema catalogue for USE_FAKES=true and tests (R7, F11).
class FakeShowRepository implements ShowRepository {
  FakeShowRepository({this.nextError, this.delay = Duration.zero});

  ApiException? nextError;
  final Duration delay;

  static const List<CastMember> _defaultCast = <CastMember>[
    CastMember(
      personId: 14212,
      personName: 'Bryan Cranston',
      characterName: 'Walter White',
      country: 'United States',
      birthday: '1956-03-07',
      gender: 'Male',
      photoMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/195/489401.jpg',
      photoOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/195/489401.jpg',
      profileUrl: 'https://www.tvmaze.com/people/14212/bryan-cranston',
    ),
    CastMember(
      personId: 14213,
      personName: 'Aaron Paul',
      characterName: 'Jesse Pinkman',
      country: 'United States',
      birthday: '1979-08-27',
      gender: 'Male',
      photoMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/269/674919.jpg',
      photoOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/269/674919.jpg',
      profileUrl: 'https://www.tvmaze.com/people/14213/aaron-paul',
    ),
    CastMember(
      personId: 14215,
      personName: 'Bob Odenkirk',
      characterName: 'Saul Goodman',
      country: 'United States',
      birthday: '1962-10-22',
      gender: 'Male',
      photoMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/4/11306.jpg',
      photoOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/4/11306.jpg',
      profileUrl: 'https://www.tvmaze.com/people/14215/bob-odenkirk',
    ),
  ];

  static const List<ShowItem> _catalogue = <ShowItem>[
    ShowItem(
      id: 169,
      name: 'Breaking Bad',
      summary: 'A high school chemistry teacher diagnosed with inoperable lung cancer turns to manufacturing and selling methamphetamine to secure his family future.',
      rating: 9.2,
      premiered: '2008-01-20',
      ended: '2013-09-29',
      runtime: 60,
      status: 'Ended',
      network: 'AMC',
      genres: <String>['Drama', 'Crime', 'Thriller'],
      posterMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/501/1253519.jpg',
      posterOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/501/1253519.jpg',
      officialSite: 'https://www.amc.com/shows/breaking-bad',
      tvmazeUrl: 'https://www.tvmaze.com/shows/169/breaking-bad',
    ),
    ShowItem(
      id: 30770,
      name: 'Chernobyl',
      summary: 'In April 1986, an explosion at the Chernobyl nuclear power plant becomes one of the worst man-made catastrophes in history.',
      rating: 9.0,
      premiered: '2019-05-06',
      ended: '2019-06-03',
      runtime: 60,
      status: 'Ended',
      network: 'HBO',
      genres: <String>['Drama', 'History', 'Thriller'],
      posterMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/193/482599.jpg',
      posterOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/193/482599.jpg',
      officialSite: 'https://www.hbo.com/chernobyl',
      tvmazeUrl: 'https://www.tvmaze.com/shows/30770/chernobyl',
    ),
    ShowItem(
      id: 44933,
      name: 'Severance',
      summary: 'Mark leads a team of office workers whose memories have been surgically divided between their work and personal lives.',
      rating: 8.6,
      premiered: '2022-02-18',
      ended: null,
      runtime: 55,
      status: 'Running',
      network: 'Apple TV+',
      genres: <String>['Drama', 'Sci-Fi', 'Thriller'],
      posterMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/549/1372692.jpg',
      posterOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/549/1372692.jpg',
      officialSite: 'https://tv.apple.com',
      tvmazeUrl: 'https://www.tvmaze.com/shows/44933/severance',
    ),
    ShowItem(
      id: 25056,
      name: 'Succession',
      summary: 'The Roy family controls one of the biggest media conglomerates in the world, sparking a ruthless battle for succession.',
      rating: 8.5,
      premiered: '2018-06-03',
      ended: '2023-05-28',
      runtime: 60,
      status: 'Ended',
      network: 'HBO',
      genres: <String>['Drama', 'Comedy'],
      posterMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/450/1127029.jpg',
      posterOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/450/1127029.jpg',
      officialSite: 'https://www.hbo.com/succession',
      tvmazeUrl: 'https://www.tvmaze.com/shows/25056/succession',
    ),
    ShowItem(
      id: 17861,
      name: 'Dark',
      summary: 'A missing child sets four families on a frantic hunt for answers as they unearth a mind-bending mystery that spans three generations.',
      rating: 8.7,
      premiered: '2017-12-01',
      ended: '2020-06-27',
      runtime: 60,
      status: 'Ended',
      network: 'Netflix',
      genres: <String>['Drama', 'Sci-Fi', 'Thriller'],
      posterMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/504/1262352.jpg',
      posterOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/504/1262352.jpg',
      officialSite: 'https://www.netflix.com/title/80100172',
      tvmazeUrl: 'https://www.tvmaze.com/shows/17861/dark',
    ),
    ShowItem(
      id: 57620,
      name: 'The Bear',
      summary: 'A young chef from the fine dining world returns to Chicago to run his family sandwich shop amid chaos and ambition.',
      rating: 8.4,
      premiered: '2022-06-23',
      ended: null,
      runtime: 35,
      status: 'Running',
      network: 'FX on Hulu',
      genres: <String>['Drama', 'Comedy'],
      posterMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/520/1301980.jpg',
      posterOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/520/1301980.jpg',
      officialSite: 'https://www.fxnetworks.com/shows/the-bear',
      tvmazeUrl: 'https://www.tvmaze.com/shows/57620/the-bear',
    ),
    ShowItem(
      id: 46562,
      name: 'The Last of Us',
      summary: 'Twenty years after modern civilization has been destroyed, Joel is hired to smuggle Ellie out of an oppressive quarantine zone.',
      rating: 8.5,
      premiered: '2023-01-15',
      ended: null,
      runtime: 60,
      status: 'Running',
      network: 'HBO',
      genres: <String>['Drama', 'Sci-Fi', 'Thriller'],
      posterMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/563/1409008.jpg',
      posterOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/563/1409008.jpg',
      officialSite: 'https://www.hbo.com/the-last-of-us',
      tvmazeUrl: 'https://www.tvmaze.com/shows/46562/the-last-of-us',
    ),
    ShowItem(
      id: 618,
      name: 'Better Call Saul',
      summary: 'The trials and tribulations of criminal lawyer Jimmy McGill in the years leading up to his fateful run-in with Walter White.',
      rating: 8.7,
      premiered: '2015-02-08',
      ended: '2022-08-15',
      runtime: 55,
      status: 'Ended',
      network: 'AMC',
      genres: <String>['Drama', 'Crime'],
      posterMedium: 'https://static.tvmaze.com/uploads/images/medium_portrait/501/1253515.jpg',
      posterOriginal: 'https://static.tvmaze.com/uploads/images/original_untouched/501/1253515.jpg',
      officialSite: 'https://www.amc.com/shows/better-call-saul',
      tvmazeUrl: 'https://www.tvmaze.com/shows/618/better-call-saul',
    ),
  ];

  @override
  Future<ShowPage> fetchShows({int page = 0, String query = ''}) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    final clean = query.trim().toLowerCase();
    final filtered = clean.isEmpty
        ? _catalogue
        : _catalogue
              .where(
                (s) =>
                    s.name.toLowerCase().contains(clean) ||
                    s.genres.any((g) => g.toLowerCase().contains(clean)),
              )
              .toList(growable: false);

    const perPage = 4;
    final start = page * perPage;
    if (start >= filtered.length) {
      return ShowPage(
        items: const <ShowItem>[],
        page: page,
        hasNextPage: false,
      );
    }
    final end = (start + perPage).clamp(0, filtered.length);
    return ShowPage(
      items: filtered.sublist(start, end),
      page: page,
      hasNextPage: end < filtered.length,
    );
  }

  @override
  Future<ShowItem> fetchShowDetail(int id) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    for (final show in _catalogue) {
      if (show.id == id) {
        return show;
      }
    }
    throw const NotFoundException();
  }

  @override
  Future<List<CastMember>> fetchShowCast(int showId) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    return _defaultCast;
  }

  @override
  Future<List<ShowItem>> fetchPersonCredits(int personId) async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    return _catalogue.take(4).toList(growable: false);
  }
}
