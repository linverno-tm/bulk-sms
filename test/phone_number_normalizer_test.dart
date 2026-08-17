import 'package:flutter_test/flutter_test.dart';
import 'package:sms/services/phone_number_normalizer.dart';

void main() {
  final normalizer = PhoneNumberNormalizer();

  group('accepted input formats', () {
    test('9-digit local number gets the 998 country prefix', () {
      expect(normalizer.normalize('901234567'), '998901234567');
    });

    test('spaced local format', () {
      expect(normalizer.normalize('90 123 45 67'), '998901234567');
    });

    test('international format with plus and spaces', () {
      expect(normalizer.normalize('+998 90 123 45 67'), '998901234567');
    });

    test('already normalized number passes through', () {
      expect(normalizer.normalize('998901234567'), '998901234567');
    });

    test('dashes and parentheses are stripped', () {
      expect(normalizer.normalize('998-90-123-45-67'), '998901234567');
      expect(normalizer.normalize('(90)1234567'), '998901234567');
    });

    test('00 international prefix is unwrapped', () {
      expect(normalizer.normalize('00998901234567'), '998901234567');
    });

    test('leading zero on a 10-digit local number is dropped', () {
      expect(normalizer.normalize('0901234567'), '998901234567');
    });

    test('surrounding whitespace is trimmed', () {
      expect(normalizer.normalize('   998901234567   '), '998901234567');
    });
  });

  group('non-breaking and narrow spaces', () {
    // Spreadsheets and messaging apps love pasting these in place of U+0020.
    test('U+00A0 non-breaking space', () {
      expect(normalizer.normalize('998 90 123 45 67'),
          '998901234567');
    });

    test('U+2007 figure space', () {
      expect(normalizer.normalize('998 901234567'), '998901234567');
    });

    test('U+202F narrow no-break space', () {
      expect(normalizer.normalize('998 901234567'), '998901234567');
    });
  });

  group('Excel numeric artefacts', () {
    test('numeric cell read as int', () {
      expect(normalizer.normalize(998901234567), '998901234567');
    });

    test('trailing .0 from a float cell', () {
      expect(normalizer.normalize('998901234567.0'), '998901234567');
      expect(normalizer.normalize('998901234567.000'), '998901234567');
    });

    test('scientific notation from a narrow column', () {
      expect(normalizer.normalize('9.98901234567E11'), '998901234567');
      expect(normalizer.normalize('9.98901234567e+11'), '998901234567');
    });
  });

  group('rejected input', () {
    test('null and empty', () {
      expect(normalizer.normalize(null), isNull);
      expect(normalizer.normalize(''), isNull);
      expect(normalizer.normalize('   '), isNull);
    });

    test('non-numeric text', () {
      expect(normalizer.normalize('abc'), isNull);
      expect(normalizer.normalize('not a phone'), isNull);
    });

    test('too short', () {
      expect(normalizer.normalize('90123456'), isNull);
      expect(normalizer.normalize('12345'), isNull);
    });

    test('too long', () {
      expect(normalizer.normalize('9989012345671234'), isNull);
    });

    test('valid length but wrong country code', () {
      expect(normalizer.normalize('997901234567'), isNull);
      expect(normalizer.normalize('+7 900 123 45 67'), isNull);
    });
  });

  group('deduplication contract', () {
    test('different formats of the same number collapse to one entry', () {
      final inputs = <String>[
        '901234567',
        '90 123 45 67',
        '+998 90 123 45 67',
        '998-90-123-45-67',
        '00998901234567',
        '998901234567.0',
      ];

      final normalized = inputs
          .map(normalizer.normalize)
          .whereType<String>()
          .toSet();

      expect(normalized, hasLength(1));
      expect(normalized.single, '998901234567');
    });
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:sms/services/phone_number_normalizer.dart';

void main() {
  final normalizer = PhoneNumberNormalizer();

  test('acceptance samples are normalized correctly', () {
    expect(normalizer.normalize('90 107 55 08'), '998901075508');
    expect(normalizer.normalize('+998 90 107 55 08'), '998901075508');
    expect(normalizer.normalize('998-90-107-55-08'), '998901075508');
    expect(normalizer.normalize('(90)1075508'), '998901075508');
    expect(normalizer.normalize('abc'), isNull);
    expect(normalizer.normalize('90107550'), isNull);
  });
}
