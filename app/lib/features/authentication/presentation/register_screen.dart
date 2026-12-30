import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/responsive/breakpoints.dart';
import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_tokens.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_card.dart';
import '../../../l10n/app_localizations.dart';
import '../data/mock_auth_repository.dart';
import '../domain/auth_models.dart';
import 'widgets/auth_page_shell.dart';

/// S03 — Registration Screen (responsive 2-column form on desktop, 1-column on mobile).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _consentChecked = false;
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _errorMessage = null);
    if (!_formKey.currentState!.validate()) return;

    if (!_consentChecked) {
      setState(
        () => _errorMessage = AppLocalizations.of(context).valConsentRequired,
      );
      return;
    }

    setState(() => _isLoading = true);
    final result = await ref
        .read(authRepositoryProvider)
        .register(
          fullName: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          password: _passwordController.text,
        );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!result.isSuccess) {
      final l10n = AppLocalizations.of(context);
      setState(
        () => _errorMessage = switch (result.errorCode) {
          AuthErrorCode.emailAlreadyExists => l10n.registerErrorEmailExists,
          AuthErrorCode.backendConnectionFailure => l10n.loginErrorConnection,
          _ => l10n.loginErrorServer,
        },
      );
      return;
    }

    ref.read(pendingAuthEmailProvider.notifier).setEmail(_emailController.text);
    context.go(AppRoutes.verifyOtp);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isMobile = Breakpoints.of(context) == ScreenSizeClass.mobile;

    return AuthPageShell(
      footerLabel: l10n.registerFooter,
      maxContentWidth: 560,
      onBrandTap: () => context.go(AppRoutes.welcome),
      trailingAction: TextButton(
        onPressed: () => context.go(AppRoutes.login),
        child: Text(l10n.actionSignIn),
      ),
      child: AppCard(
        padding: EdgeInsets.all(isMobile ? 20 : 28),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.registerTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: AppColors.primaryNavy,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.registerSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 20),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.errorContainer,
                    borderRadius: BorderRadius.circular(
                      AppTokens.radiusDefault,
                    ),
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 18,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              _LabeledField(
                label: l10n.fieldFullNameLabel,
                child: TextFormField(
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(hintText: l10n.fieldFullNameHint),
                  validator: (v) =>
                      (v?.trim().isEmpty ?? true) ? l10n.valRequired : null,
                ),
              ),
              const SizedBox(height: 16),
              _ResponsivePair(
                isMobile: isMobile,
                left: _LabeledField(
                  label: l10n.fieldEmailLabel,
                  child: TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(hintText: l10n.fieldEmailHint),
                    validator: (v) {
                      final text = v?.trim() ?? '';
                      if (text.isEmpty) return l10n.valRequired;
                      if (!AppValidators.isValidEmail(text)) {
                        return l10n.valEmailInvalid;
                      }
                      return null;
                    },
                  ),
                ),
                right: _LabeledField(
                  label: l10n.fieldPhoneLabel,
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(hintText: l10n.fieldPhoneHint),
                    validator: (v) {
                      final text = v?.trim() ?? '';
                      if (text.isEmpty) return l10n.valRequired;
                      if (!AppValidators.isValidIndianPhone(text)) {
                        return l10n.valPhoneInvalid;
                      }
                      return null;
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _ResponsivePair(
                isMobile: isMobile,
                left: _LabeledField(
                  label: l10n.fieldPasswordLabel,
                  child: TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: l10n.fieldNewPasswordHint,
                      suffixIcon: IconButton(
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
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
                ),
                right: _LabeledField(
                  label: l10n.fieldConfirmPasswordLabel,
                  child: TextFormField(
                    controller: _confirmController,
                    obscureText: _obscureConfirm,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: l10n.fieldConfirmPasswordHint,
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _obscureConfirm = !_obscureConfirm),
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
                ),
              ),
              const SizedBox(height: 16),
              Material(
                color: AppColors.surfaceContainerLow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTokens.radiusDefault),
                  side: const BorderSide(color: AppColors.outlineVariant),
                ),
                clipBehavior: Clip.antiAlias,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: CheckboxListTile(
                    value: _consentChecked,
                    onChanged: (v) => setState(() {
                      _consentChecked = v ?? false;
                      if (_consentChecked) _errorMessage = null;
                    }),
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                    title: Text(
                      l10n.registerConsent,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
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
                    : Text(l10n.registerSubmit),
              ),
              const SizedBox(height: 18),
              const Divider(height: 1),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.registerAlreadyHave,
                    style: theme.textTheme.bodySmall,
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.login),
                    child: Text(l10n.registerSignInInstead),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: AppColors.primaryNavy),
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _ResponsivePair extends StatelessWidget {
  const _ResponsivePair({
    required this.isMobile,
    required this.left,
    required this.right,
  });

  final bool isMobile;
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    if (isMobile) {
      return Column(children: [left, const SizedBox(height: 16), right]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: left),
        const SizedBox(width: 16),
        Expanded(child: right),
      ],
    );
  }
}
