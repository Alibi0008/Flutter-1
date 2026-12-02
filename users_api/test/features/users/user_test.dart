import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

const _user1Json = r'''
{"id":1,"name":"Leanne Graham","username":"Bret","email":"Sincere@april.biz",
"address":{"street":"Kulas Light","suite":"Apt. 556","city":"Gwenborough",
"zipcode":"92998-3874","geo":{"lat":"-37.3159","lng":"81.1496"}},
"phone":"1-770-736-8031 x56442","website":"hildegard.org",
"company":{"name":"Romaguera-Crona","catchPhrase":"Multi-layered client-server neural-net","bs":"harness real-time e-markets"}}
''';

void main() {
  group('User.fromJson', () {
    test('parses valid user 1 JSON and round-trips through toJson', () {
      final u = User.fromJson(jsonDecode(_user1Json) as Map<String, dynamic>);

      expect(u.name, 'Leanne Graham');
      expect(u.address.city, 'Gwenborough');
      expect(u.address.geo.lat, -37.3159);
      expect(u.phoneDigits, '1770736803156442');
      expect(User.fromJson(u.toJson()), u);
    });

    test('id as a string throws TypeError', () {
      final m = jsonDecode(_user1Json) as Map<String, dynamic>..['id'] = '1';
      expect(() => User.fromJson(m), throwsA(isA<TypeError>()));
    });

    test('website is nullable', () {
      final m = jsonDecode(_user1Json) as Map<String, dynamic>
        ..['website'] = null;
      expect(User.fromJson(m).website, isNull);
    });
  });

  group('Geo.fromJson', () {
    test('lat as a double instead of String throws TypeError', () {
      final json = <String, dynamic>{'lat': -37.3159, 'lng': '81.1496'};
      expect(() => Geo.fromJson(json), throwsA(isA<TypeError>()));
    });
  });
}
