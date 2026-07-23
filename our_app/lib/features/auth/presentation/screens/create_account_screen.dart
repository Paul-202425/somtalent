import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl_phone_field/intl_phone_field.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/social_sign_in_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/auth_providers.dart';
import '../widgets/somtalent_logo.dart';

class CreateAccountScreen extends ConsumerStatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  ConsumerState<CreateAccountScreen> createState() =>
      _CreateAccountScreenState();
}

class _CreateAccountScreenState extends ConsumerState<CreateAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _fullPhoneNumber = '';

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await ref
        .read(authControllerProvider.notifier)
        .signUpWithEmail(
          fullName: _fullNameController.text.trim(),
          email: _emailController.text.trim(),
          phoneNumber: _fullPhoneNumber,
          password: _passwordController.text,
        );
    if (!mounted) return;
    if (ok) {
      context.go(RoutePaths.onboarding);
    }
  }

  Future<void> _continueWithGoogle() async {
    final ok = await ref
        .read(authControllerProvider.notifier)
        .signInWithGoogle();
    if (!mounted) return;
    if (ok) context.go(RoutePaths.onboarding);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    ref.listen(authControllerProvider, (previous, next) {
      final error = next.error;
      if (error != null) {
        AppSnackbar.showError(context, error.toString());
      }
    });

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SomTalentLogo(size: 24),
                const SizedBox(height: 24),
                Text(l10n.createAccount, style: theme.textTheme.headlineLarge),
                const SizedBox(height: 6),
                Text(l10n.startYourJourney, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 24),
                SocialSignInButton(
                  label: l10n.continueWithGoogle,
                  icon: const Icon(Icons.g_mobiledata, size: 24),
                  isLoading: isLoading,
                  onPressed: isLoading ? null : _continueWithGoogle,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(child: Divider(color: theme.dividerColor)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(l10n.or, style: theme.textTheme.bodySmall),
                    ),
                    Expanded(child: Divider(color: theme.dividerColor)),
                  ],
                ),
                const SizedBox(height: 20),
                AppTextField(
                  label: l10n.fullName,
                  controller: _fullNameController,
                  hintText: l10n.fullNameHint,
                  textInputAction: TextInputAction.next,
                  validator: Validators.fullName,
                  autofillHints: const [AutofillHints.name],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: l10n.email,
                  controller: _emailController,
                  hintText: l10n.emailHint,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  validator: Validators.email,
                  autofillHints: const [AutofillHints.email],
                ),
                const SizedBox(height: 16),
                Text(l10n.phoneNumber, style: theme.textTheme.labelLarge),
                const SizedBox(height: 6),
                IntlPhoneField(
                  initialCountryCode: 'SO',
                  textInputAction: TextInputAction.next,
                  style: TextStyle(color: theme.colorScheme.onSurface),
                  decoration: const InputDecoration(hintText: '63 123 4567'),
                  validator: (phone) =>
                      Validators.phoneNumber(phone?.number),
                  onChanged: (phone) =>
                      _fullPhoneNumber = phone.completeNumber,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: l10n.password,
                  controller: _passwordController,
                  hintText: l10n.passwordHint,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  validator: Validators.password,
                  autofillHints: const [AutofillHints.newPassword],
                  onChanged: (_) {},
                ),
                const SizedBox(height: 24),
                PrimaryButton(
                  label: l10n.continueLabel,
                  isLoading: isLoading,
                  onPressed: isLoading ? null : _submit,
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text.rich(
                    TextSpan(
                      style: theme.textTheme.bodySmall,
                      children: [
                        TextSpan(text: l10n.termsAgreement),
                        TextSpan(
                          text: l10n.termsOfService,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        TextSpan(text: l10n.and),
                        TextSpan(
                          text: l10n.privacyPolicy,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: () => context.pushReplacement(RoutePaths.signIn),
                    child: Text.rich(
                      TextSpan(
                        text: l10n.alreadyHaveAccount,
                        children: [
                          TextSpan(
                            text: l10n.signIn,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
