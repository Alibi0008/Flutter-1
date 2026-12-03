import 'package:flutter_test/flutter_test.dart';

import '../../warmups/warmup3_form/validators.dart';

void main() {
  group('Warm-up 3 validators', () {
    test('validateEmail accepts valid email and rejects invalid', () {
      expect(validateEmail('alibi@kbtu.kz'), isNull);
      expect(validateEmail('not-an-email'), isNotNull);
      expect(validateEmail(''), isNotNull);
    });

    test('validatePassword requires at least 8 characters', () {
      expect(validatePassword('12345678'), isNull);
      expect(validatePassword('short'), isNotNull);
      expect(validatePassword(null), isNotNull);
    });
  });
}
