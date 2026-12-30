import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../domain/auth_models.dart';
import '../../shared/data/api_repositories.dart';
import '../../shared/data/mock_repository.dart';

/// In-memory mock authentication repository for Phase 1 frontend testing.
///
/// SECURITY / HONESTY NOTE:
/// - Never sends real SMS or email OTPs.
/// - Fixed test OTP is `123456` (clearly labelled in the UI as DEMO/MOCK).
/// - Will be replaced by Firebase Authentication in the integration phase.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository() {
    _users[AuthRepository.demoEmail] = const MockAuthUser(
      fullName: 'Arun Kumar',
      email: AuthRepository.demoEmail,
      phone: '+91 98401 23456',
      password: AuthRepository.demoPassword,
      isVerified: true,
    );
  }

  final Map<String, MockAuthUser> _users = {};

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
    required bool keepSignedIn,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final key = email.trim().toLowerCase();
    final user = _users[key];
    if (user == null || user.password != password) {
      return const AuthResult.failure(AuthErrorCode.invalidCredentials);
    }
    return AuthResult.success(email: user.email, fullName: user.fullName);
  }

  @override
  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final key = email.trim().toLowerCase();
    if (_users.containsKey(key)) {
      return const AuthResult.failure(AuthErrorCode.emailAlreadyExists);
    }
    _users[key] = MockAuthUser(
      fullName: fullName.trim(),
      email: key,
      phone: phone.trim(),
      password: password,
      isVerified: false,
    );
    return AuthResult.success(email: key, fullName: fullName.trim());
  }

  @override
  Future<AuthResult> verifyDemoOtp({
    required String email,
    required String otp,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (otp.trim() != AuthRepository.demoOtpCode) {
      return const AuthResult.failure(AuthErrorCode.invalidOtp);
    }
    final key = email.trim().toLowerCase();
    final user = _users[key];
    if (user != null) {
      _users[key] = user.copyWith(isVerified: true);
      return AuthResult.success(email: user.email, fullName: user.fullName);
    }
    return AuthResult.success(email: key);
  }

  @override
  Future<AuthResult> requestPasswordReset({required String email}) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return const AuthResult.failure(AuthErrorCode.passwordResetUnavailable);
  }

  @override
  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    return const AuthResult.failure(AuthErrorCode.passwordResetUnavailable);
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(useMockRepositoriesProvider)
      ? MockAuthRepository()
      : _ApiAuthRepositoryAdapter(ref.watch(apiAuthRepositoryProvider)),
);

class _ApiAuthRepositoryAdapter implements AuthRepository {
  _ApiAuthRepositoryAdapter(this._repository);

  final ApiAuthRepository _repository;

  @override
  Future<AuthResult> signIn({
    required String email,
    required String password,
    required bool keepSignedIn,
  }) async {
    try {
      await _repository.login(email: email.trim(), password: password);
      return AuthResult.success(email: email.trim());
    } on DioException catch (error) {
      return AuthResult.failure(authErrorFromDioException(error));
    } on PlatformException {
      return const AuthResult.failure(AuthErrorCode.serverError);
    } on MissingPluginException {
      return const AuthResult.failure(AuthErrorCode.serverError);
    }
  }

  @override
  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      await _repository.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      return AuthResult.success(email: email, fullName: fullName);
    } on DioException catch (error) {
      return AuthResult.failure(authErrorFromDioException(error));
    } on PlatformException {
      return const AuthResult.failure(AuthErrorCode.serverError);
    } on MissingPluginException {
      return const AuthResult.failure(AuthErrorCode.serverError);
    }
  }

  @override
  Future<AuthResult> verifyDemoOtp({
    required String email,
    required String otp,
  }) async {
    if (otp == AuthRepository.demoOtpCode) {
      return AuthResult.success(email: email);
    }
    return const AuthResult.failure(AuthErrorCode.invalidOtp);
  }

  @override
  Future<AuthResult> requestPasswordReset({required String email}) async =>
      const AuthResult.failure(AuthErrorCode.passwordResetUnavailable);

  @override
  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async => const AuthResult.failure(AuthErrorCode.passwordResetUnavailable);
}

AuthErrorCode authErrorFromDioException(DioException error) {
  final statusCode = error.response?.statusCode;
  if (statusCode == 401) return AuthErrorCode.invalidCredentials;
  if (statusCode == 409) return AuthErrorCode.emailAlreadyExists;
  if (statusCode != null) return AuthErrorCode.serverError;

  switch (error.type) {
    case DioExceptionType.connectionError:
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.badCertificate:
      return AuthErrorCode.backendConnectionFailure;
    case DioExceptionType.badResponse:
    case DioExceptionType.cancel:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.unknown:
      return AuthErrorCode.serverError;
  }
}

/// Tracks the email currently moving through Registration -> OTP or Forgot -> Reset.
class PendingEmailController extends Notifier<String> {
  @override
  String build() => AuthRepository.demoEmail;

  void setEmail(String email) {
    final trimmed = email.trim();
    if (trimmed.isNotEmpty) state = trimmed;
  }
}

final pendingAuthEmailProvider =
    NotifierProvider<PendingEmailController, String>(
      PendingEmailController.new,
    );
