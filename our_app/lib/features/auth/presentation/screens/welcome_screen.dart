import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../widgets/somtalent_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SomTalentLogo(),
              const SizedBox(height: 28),
              const FlagAccentShapes(),
              const SizedBox(height: 16),
              Text(l10n.welcomeTitle, style: theme.textTheme.headlineLarge),
              const SizedBox(height: 12),
              Text(l10n.welcomeSubtitle, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 24),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          AppColors.primaryGreen.withValues(alpha: 0.15),
                          AppColors.accentRed.withValues(alpha: 0.12),
                        ],
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.groups_2_outlined,
                        size: 72,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: l10n.createAccount,
                onPressed: () => context.push(RoutePaths.createAccount),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.push(RoutePaths.signIn),
                child: Text(l10n.signIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
