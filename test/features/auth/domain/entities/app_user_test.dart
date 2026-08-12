import 'package:flutter_test/flutter_test.dart';
import 'package:kingdom_platform/features/auth/domain/entities/app_user.dart';

void main() {
  group('AppUser', () {
    test('two instances with the same fields are equal', () {
      const a = AppUser(
        id: '1',
        email: 'a@example.com',
        emailConfirmed: true,
        displayName: 'Ann',
      );
      const b = AppUser(
        id: '1',
        email: 'a@example.com',
        emailConfirmed: true,
        displayName: 'Ann',
      );

      expect(a, equals(b));
    });

    test('copyWith overrides only the given field', () {
      const original = AppUser(
        id: '1',
        email: 'a@example.com',
        emailConfirmed: false,
        displayName: 'Ann',
      );

      final confirmed = original.copyWith(emailConfirmed: true);

      expect(confirmed.emailConfirmed, isTrue);
      expect(confirmed.id, original.id);
      expect(confirmed.email, original.email);
      expect(confirmed.displayName, original.displayName);
    });

    test('displayName is nullable', () {
      const withoutName = AppUser(
        id: '1',
        email: 'a@example.com',
        emailConfirmed: true,
      );

      expect(withoutName.displayName, isNull);
    });
  });
}
