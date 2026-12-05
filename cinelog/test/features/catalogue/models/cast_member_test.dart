import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/catalogue/data/fake_show_repository.dart';
import 'package:cinelog/features/catalogue/models/cast_member.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CastMember & actor filmography', () {
    test('parses valid TVMaze cast JSON with person and character', () {
      final member = CastMember.fromJson(<String, dynamic>{
        'person': <String, dynamic>{
          'id': 14212,
          'name': 'Bryan Cranston',
          'country': <String, dynamic>{'name': 'United States'},
          'birthday': '1956-03-07',
          'gender': 'Male',
          'image': <String, dynamic>{
            'medium': 'https://example.com/bryan_m.jpg',
            'original': 'https://example.com/bryan_o.jpg',
          },
          'url': 'https://www.tvmaze.com/people/14212/bryan-cranston',
        },
        'character': <String, dynamic>{'name': 'Walter White'},
      });

      expect(member.personId, 14212);
      expect(member.personName, 'Bryan Cranston');
      expect(member.characterName, 'Walter White');
      expect(member.country, 'United States');
      expect(member.birthYearLabel, '1956');
      expect(member.photoMedium, 'https://example.com/bryan_m.jpg');
    });

    test('throws BadResponseException when person object is missing', () {
      expect(
        () => CastMember.fromJson(<String, dynamic>{}),
        throwsA(
          isA<BadResponseException>().having((e) => e.field, 'field', 'person'),
        ),
      );
    });

    test('FakeShowRepository returns cast and actor credits', () async {
      final repo = FakeShowRepository();
      final cast = await repo.fetchShowCast(169);
      expect(cast, isNotEmpty);
      expect(cast.first.personName, 'Bryan Cranston');

      final credits = await repo.fetchPersonCredits(cast.first.personId);
      expect(credits, isNotEmpty);
    });
  });
}
