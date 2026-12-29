import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/app_localizations.dart';
import '../data/mock_auth_repository.dart';
import 'widgets/auth_page_shell.dart';

/// S06 — Reset Password Screen with live password strength checklist.
class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  bool _updated = false;
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final email = ref.read(pendingAuthEmailProvider);
    final result = await ref
        .read(authRepositoryProvider)
        .resetPassword(email: email, newPassword: _passwordController.text);
    if (!mounted) return;

    if (!result.isSuccess) {
      setState(() {
        _isLoading = false;
        _errorMessage = AppLocalizations.of(context).passwordResetUnavailable;
      });
      return;
    }

    setState(() {
      _isLoading = false;
      _updated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currentPwd = _passwordController.text;
    final hasLength = AppValidators.isStrongPassword(currentPwd);
    final hasComplexity = AppValidators.hasPasswordComplexity(currentPwd);

    return AuthPageShell(
      footerLabel: l10n.resetFooter,
      maxContentWidth: 440,
      onBrandTap: () => context.go(AppRoutes.welcome),
      trailingAction: TextButton(
        onPressed: () => context.go(AppRoutes.login),
        child: Text(l10n.actionBackToSignIn),
      ),
      child: AppCard(
        padding: const EdgeInsets.all(28),
        child: _updated
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.verified_outlined,
                        color: AppColors.deepTeal,
                        size: 22,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    l10n.resetSuccessTitle,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.resetSuccessBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => context.go(AppRoutes.login),
                    child: Text(l10n.actionSignIn),
                  ),
                ],
              )
            : Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.resetTitle,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.resetSubtitle,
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
                      l10n.resetNewPasswordLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscureNew,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: l10n.resetNewPasswordHint,
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _obscureNew = !_obscureNew),
                          icon: Icon(
                            _obscureNew
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 18,
                          ),
                        ),
                      ),
                      validator: (v) {
                        final text = v ?? '';
                        if (text.isEmpty) return l10n.valRequired;
                        if (!AppValidators.isStrongPassword(text)) {
                          return l10n.valPasswordShort;
                        }
                        if (!AppValidators.hasPasswordComplexity(text)) {
                          return l10n.valPasswordWeak;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.fieldConfirmPasswordLabel,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryNavy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _confirmController,
                      obscureText: _obscureConfirm,
                      decoration: InputDecoration(
                        hintText: l10n.resetConfirmPasswordHint,
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscureConfirm = !_obscureConfirm,
                          ),
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 18,
                          ),
                        ),
                      ),
                      validator: (v) {
                        if ((v ?? '').isEmpty) return l10n.valRequired;
                        if (v != _passwordController.text) {
                          return l10n.valPasswordMismatch;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow,
                        borderRadius:
                            BorderRadius.circular(AppTokens.radiusDefault),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        children: [
                          _RuleRow(
                            met: hasLength,
                            text: l10n.resetRuleLength,
                          ),
                          const SizedBox(height: 8),
                          _RuleRow(
                            met: hasComplexity,
                            text: l10n.resetRuleComplexity,
                          ),
                        ],
                      ),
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
                          : Text(l10n.resetSubmit),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.met, required this.text});

  final bool met;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = met ? AppColors.deepTeal : AppColors.onSurfaceVariant;
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle_outline : Icons.circle_outlined,
          size: 16,
          color: color,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: met ? FontWeight.w600 : FontWeight.w400,
                ),
          ),
        ),
      ],
    );
  }
}
