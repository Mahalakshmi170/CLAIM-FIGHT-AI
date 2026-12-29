/// Authentication domain errors returned by [AuthRepository].
enum AuthErrorCode {
  invalidCredentials,
  emailAlreadyExists,
  invalidOtp,
  userNotFound,
  backendConnectionFailure,
  serverError,
  passwordResetUnavailable,
}

class AuthResult {
  const AuthResult._({
    required this.isSuccess,
    this.errorCode,
    this.email,
    this.fullName,
  });

  const AuthResult.success({String? email, String? fullName})
      : this._(isSuccess: true, email: email, fullName: fullName);

  const AuthResult.failure(AuthErrorCode code)
      : this._(isSuccess: false, errorCode: code);

  final bool isSuccess;
  final AuthErrorCode? errorCode;
  final String? email;
  final String? fullName;
}

class MockAuthUser {
  const MockAuthUser({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
    required this.isVerified,
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;
  final bool isVerified;

  MockAuthUser copyWith({
    String? fullName,
    String? phone,
    String? password,
    bool? isVerified,
  }) {
    return MockAuthUser(
      fullName: fullName ?? this.fullName,
      email: email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      isVerified: isVerified ?? this.isVerified,
    );
  }
}

/// Abstract authentication repository interface.
/// Replaced with Firebase Authentication + FastAPI token exchange in a later phase.
abstract interface class AuthRepository {
  static const String demoEmail = 'arun.kumar@example.in';
  static const String demoPassword = r'Claim@2026';
  static const String demoOtpCode = '123456';

  Future<AuthResult> signIn({
    required String email,
    required String password,
    required bool keepSignedIn,
  });

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  Future<AuthResult> verifyDemoOtp({
    required String email,
    required String otp,
  });

  Future<AuthResult> requestPasswordReset({required String email});

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  });
}
