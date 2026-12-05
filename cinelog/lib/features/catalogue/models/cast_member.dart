import 'package:cinelog/core/api/api_exception.dart';

/// Domain model for an actor and their character from TVMaze /shows/{id}/cast.
class CastMember {
  const CastMember({
    required this.personId,
    required this.personName,
    required this.characterName,
    required this.country,
    required this.birthday,
    required this.gender,
    required this.photoMedium,
    required this.photoOriginal,
    required this.profileUrl,
  });

  final int personId;
  final String personName;
  final String characterName;
  final String? country;
  final String? birthday;
  final String? gender;
  final String? photoMedium;
  final String? photoOriginal;
  final String profileUrl;

  String get birthYearLabel {
    final b = birthday;
    if (b == null || b.length < 4) {
      return 'N/A';
    }
    return b.substring(0, 4);
  }

  factory CastMember.fromJson(Map<String, dynamic> json) {
    final person = json['person'];
    if (person is! Map<String, dynamic>) {
      throw const BadResponseException(
        'Missing person object in cast entry',
        resource: 'cast',
        field: 'person',
      );
    }
    final idRaw = person['id'];
    if (idRaw is! int) {
      throw const BadResponseException(
        'Invalid person id in cast entry',
        resource: 'cast',
        field: 'person.id',
      );
    }
    final nameRaw = person['name'];
    if (nameRaw is! String || nameRaw.trim().isEmpty) {
      throw const BadResponseException(
        'Invalid person name in cast entry',
        resource: 'cast',
        field: 'person.name',
      );
    }

    final character = json['character'];
    String roleName = 'Cast';
    String? charMedium;
    if (character is Map<String, dynamic>) {
      final rawCharName = character['name'];
      if (rawCharName is String && rawCharName.trim().isNotEmpty) {
        roleName = rawCharName.trim();
      }
      final charImage = character['image'];
      if (charImage is Map<String, dynamic>) {
        charMedium = charImage['medium'] as String?;
      }
    }

    final personImage = person['image'];
    String? medium;
    String? original;
    if (personImage is Map<String, dynamic>) {
      medium = personImage['medium'] as String?;
      original = personImage['original'] as String?;
    }

    final countryMap = person['country'];
    String? countryName;
    if (countryMap is Map<String, dynamic>) {
      countryName = countryMap['name'] as String?;
    }

    return CastMember(
      personId: idRaw,
      personName: nameRaw.trim(),
      characterName: roleName,
      country: countryName,
      birthday: person['birthday'] as String?,
      gender: person['gender'] as String?,
      photoMedium: medium ?? charMedium,
      photoOriginal: original ?? medium ?? charMedium,
      profileUrl:
          (person['url'] as String?) ?? 'https://www.tvmaze.com/people/$idRaw',
    );
  }
}
