import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../../shared/data/mock_repository.dart';
import '../data/mock_auth_repository.dart';
import '../domain/auth_models.dart';
import 'widgets/auth_page_shell.dart';

/// S04 — Demo / Mock OTP Verification Screen.
/// Explicitly warns that NO real SMS or email OTP is sent in Phase 1 mock mode.
class OtpVerificationScreen extends ConsumerStatefulWidget {
  const OtpVerificationScreen({super.key});

  @override
  ConsumerState<OtpVerificationScreen> createState() =>
      _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends ConsumerState<OtpVerificationScreen> {
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focusNodes = List.generate(6, (_) => FocusNode());

  Timer? _timer;
  int _secondsRemaining = 45;
  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsRemaining = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  String get _otpValue => _controllers.map((c) => c.text).join();

  void _fillTestOtp() {
    const code = AuthRepository.demoOtpCode;
    for (var i = 0; i < 6; i++) {
      _controllers[i].text = code[i];
    }
    setState(() {
      _errorMessage = null;
      _infoMessage = null;
    });
  }

  void _resendCode() {
    _startCountdown();
    setState(() {
      _errorMessage = null;
      _infoMessage = AppLocalizations.of(context).otpResendSuccess;
    });
  }

  Future<void> _verify() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _errorMessage = null;
      _infoMessage = null;
    });

    final otp = _otpValue;
    if (!AppValidators.isValidOtp(otp)) {
      setState(() => _errorMessage = l10n.valOtpLength);
      return;
    }

    setState(() => _isLoading = true);
    final email = ref.read(pendingAuthEmailProvider);
    final result = await ref
        .read(authRepositoryProvider)
        .verifyDemoOtp(email: email, otp: otp);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.isSuccess) {
      setState(() => _errorMessage = l10n.otpErrorInvalid);
      return;
    }

    ref.read(isAuthenticatedProvider.notifier).signInDemo();
    ref.invalidate(currentUserProvider);
    ref.invalidate(accountPreferencesProvider);
    context.go(AppRoutes.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final email = ref.watch(pendingAuthEmailProvider);

    return AuthPageShell(
      footerLabel: l10n.otpFooter,
      maxContentWidth: 460,
      onBrandTap: () => context.go(AppRoutes.welcome),
      trailingAction: TextButton(
        onPressed: () => context.go(AppRoutes.register),
        child: Text(l10n.otpChangeEmail),
      ),
      child: Column(
        children: [
          AppCard(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.mark_email_read_outlined,
                        color: AppColors.deepTeal,
                        size: 22,
                      ),
                    ),
                    StatusPill(
                      label: l10n.demoDataBadge,
                      tone: StatusPillTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.otpTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.otpSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: AppTypography.mono(
                    size: 13,
                    weight: FontWeight.w600,
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.otpFieldLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.primaryNavy,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < 6; i++) ...[
                      Expanded(
                        child: TextField(
                          controller: _controllers[i],
                          focusNode: _focusNodes[i],
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          style: AppTypography.mono(
                            size: 18,
                            weight: FontWeight.w700,
                            color: AppColors.primaryNavy,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            counterText: '',
                            contentPadding: EdgeInsets.symmetric(vertical: 14),
                          ),
                          onChanged: (val) {
                            if (val.isNotEmpty && i < 5) {
                              _focusNodes[i + 1].requestFocus();
                            } else if (val.isEmpty && i > 0) {
                              _focusNodes[i - 1].requestFocus();
                            }
                          },
                        ),
                      ),
                      if (i < 5) const SizedBox(width: 8),
                    ],
                  ],
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (_infoMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _infoMessage!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.deepTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      l10n.otpResendCountdown(_secondsRemaining),
                      style: theme.textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: _secondsRemaining == 0 ? _resendCode : null,
                      child: Text(l10n.otpResendAction),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _isLoading ? null : _verify,
                  child: _isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(l10n.otpSubmit),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _fillTestOtp,
                  child: Text(l10n.otpFillTestCode),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
              border: Border.all(
                color: AppColors.secondaryBlue.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppColors.onPrimaryContainer,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.otpMockBanner,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.onPrimaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
