import 'package:cinelog/features/catalogue/models/cast_member.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/catalogue/models/show_page.dart';

/// Contract for browsing shows, cast members, and actor filmographies (R7, R10).
abstract interface class ShowRepository {
  Future<ShowPage> fetchShows({int page = 0, String query = ''});

  Future<ShowItem> fetchShowDetail(int id);

  Future<List<CastMember>> fetchShowCast(int showId);

  Future<List<ShowItem>> fetchPersonCredits(int personId);
}
