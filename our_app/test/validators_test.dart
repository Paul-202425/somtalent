import 'package:flutter_test/flutter_test.dart';
import 'package:our_app/core/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects an empty value', () {
      expect(Validators.email(''), 'Email is required');
    });

    test('rejects a malformed address', () {
      expect(Validators.email('not-an-email'), 'Enter a valid email address');
    });

    test('accepts a well-formed address', () {
      expect(Validators.email('hodan@example.com'), isNull);
    });
  });

  group('Validators.password', () {
    test('rejects passwords shorter than 8 characters', () {
      expect(
        Validators.password('abc123'),
        'Password must be at least 8 characters',
      );
    });

    test('rejects passwords missing a digit', () {
      expect(
        Validators.password('abcdefgh'),
        'Password must contain a letter and a number',
      );
    });

    test('accepts a password with letters and numbers', () {
      expect(Validators.password('abcd1234'), isNull);
    });
  });

  group('Validators.phoneNumber', () {
    test('rejects a number that is too short', () {
      expect(Validators.phoneNumber('123'), 'Enter a valid phone number');
    });

    test('accepts a Somaliland-format number', () {
      expect(Validators.phoneNumber('+252 63 123 4567'), isNull);
    });
  });

  group('Validators.fullName', () {
    test('requires both a first and last name', () {
      expect(Validators.fullName('Hodan'), 'Enter your first and last name');
    });

    test('accepts a full name', () {
      expect(Validators.fullName('Hodan Ahmed'), isNull);
    });
  });
}
