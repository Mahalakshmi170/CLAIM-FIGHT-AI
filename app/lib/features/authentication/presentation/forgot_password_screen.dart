import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../l10n/app_localizations.dart';
import '../data/mock_auth_repository.dart';
import 'widgets/auth_page_shell.dart';

/// S05 — Forgot Password Screen (demo reset flow with clear mock notice).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  bool _submitted = false;
  String _submittedEmail = '';
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final email = _emailController.text.trim();
    final result = await ref
        .read(authRepositoryProvider)
        .requestPasswordReset(email: email);
    if (!mounted) return;

    if (!result.isSuccess) {
      setState(() {
        _isLoading = false;
        _errorMessage = AppLocalizations.of(context).passwordResetUnavailable;
      });
      return;
    }

    ref.read(pendingAuthEmailProvider.notifier).setEmail(email);
    setState(() {
      _isLoading = false;
      _submitted = true;
      _submittedEmail = email;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return AuthPageShell(
      footerLabel: l10n.forgotFooter,
      maxContentWidth: 440,
      onBrandTap: () => context.go(AppRoutes.welcome),
      trailingAction: TextButton(
        onPressed: () => context.go(AppRoutes.login),
        child: Text(l10n.actionBackToSignIn),
      ),
      child: AppCard(
        padding: const EdgeInsets.all(28),
        child: _submitted
            ? Column(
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
                          Icons.check_circle_outline,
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
                    l10n.forgotSuccessTitle,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.forgotSuccessBody(_submittedEmail),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.resetPassword),
                    child: Text(l10n.forgotProceedReset),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () => context.go(AppRoutes.login),
                    icon: const Icon(Icons.arrow_back, size: 16),
                    label: Text(l10n.actionReturnToSignIn),
                  ),
                ],
              )
            : Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius:
                              BorderRadius.circular(AppTokens.radiusDefault),
                        ),
                        child: const Icon(
                          Icons.lock_reset_outlined,
                          color: AppColors.primaryNavy,
                          size: 22,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      l10n.forgotTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.forgotSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_errorMessage != null) ...[
                      Text(
                        _errorMessage!,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      l10n.forgotEmailLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        hintText: l10n.fieldEmailHint,
                        prefixIcon: const Icon(Icons.mail_outline, size: 18),
                      ),
                      validator: (v) {
                        final text = v?.trim() ?? '';
                        if (text.isEmpty) return l10n.valRequired;
                        if (!AppValidators.isValidEmail(text)) {
                          return l10n.valEmailInvalid;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      child: _isLoading
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(l10n.forgotSubmit),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: () => context.go(AppRoutes.login),
                      icon: const Icon(Icons.arrow_back, size: 16),
                      label: Text(l10n.actionReturnToSignIn),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
