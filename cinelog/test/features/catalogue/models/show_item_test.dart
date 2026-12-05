import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ShowItem.fromJson', () {
    test('parses valid TVMaze payload and strips HTML from summary', () {
      final show = ShowItem.fromJson(<String, dynamic>{
        'id': 169,
        'name': 'Breaking Bad',
        'summary': '<p>A <b>chemistry</b> teacher turns to crime.</p>',
        'rating': <String, dynamic>{'average': 9.2},
        'premiered': '2008-01-20',
        'runtime': 60,
        'status': 'Ended',
        'network': <String, dynamic>{'name': 'AMC'},
        'genres': <String>['Drama', 'Crime'],
        'image': <String, dynamic>{
          'medium': 'https://example.com/m.jpg',
          'original': 'https://example.com/o.jpg',
        },
        'url': 'https://www.tvmaze.com/shows/169',
      });

      expect(show.id, 169);
      expect(show.name, 'Breaking Bad');
      expect(show.summary, 'A chemistry teacher turns to crime.');
      expect(show.ratingLabel, '9.2');
      expect(show.yearLabel, '2008');
      expect(show.network, 'AMC');
      expect(show.genres, <String>['Drama', 'Crime']);
    });

    test('throws BadResponseException with field when name is missing', () {
      expect(
        () => ShowItem.fromJson(<String, dynamic>{'id': 10}),
        throwsA(
          isA<BadResponseException>().having((e) => e.field, 'field', 'name'),
        ),
      );
    });
  });
}
