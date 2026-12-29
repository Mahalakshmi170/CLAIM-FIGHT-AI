import 'package:claim_fight_ai/features/authentication/data/mock_auth_repository.dart';
import 'package:claim_fight_ai/features/authentication/domain/auth_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MockAuthRepository (Phase 1)', () {
    test('signs in with pre-seeded demo credentials and rejects wrong password',
        () async {
      final repo = MockAuthRepository();
      final ok = await repo.signIn(
        email: AuthRepository.demoEmail,
        password: AuthRepository.demoPassword,
        keepSignedIn: true,
      );
      expect(ok.isSuccess, isTrue);

      final bad = await repo.signIn(
        email: AuthRepository.demoEmail,
        password: 'WrongPassword1',
        keepSignedIn: false,
      );
      expect(bad.isSuccess, isFalse);
      expect(bad.errorCode, AuthErrorCode.invalidCredentials);
    });

    test('registers new user, prevents duplicates, and verifies demo OTP 123456',
        () async {
      final repo = MockAuthRepository();
      final reg = await repo.register(
        fullName: 'Meena Nair',
        email: 'meena@example.in',
        phone: '+91 98765 43210',
        password: 'Password123',
      );
      expect(reg.isSuccess, isTrue);

      final dup = await repo.register(
        fullName: 'Meena Nair',
        email: 'meena@example.in',
        phone: '+91 98765 43210',
        password: 'Password123',
      );
      expect(dup.isSuccess, isFalse);
      expect(dup.errorCode, AuthErrorCode.emailAlreadyExists);

      final wrongOtp = await repo.verifyDemoOtp(
        email: 'meena@example.in',
        otp: '000000',
      );
      expect(wrongOtp.isSuccess, isFalse);
      expect(wrongOtp.errorCode, AuthErrorCode.invalidOtp);

      final rightOtp = await repo.verifyDemoOtp(
        email: 'meena@example.in',
        otp: AuthRepository.demoOtpCode,
      );
      expect(rightOtp.isSuccess, isTrue);
    });
  });
}
