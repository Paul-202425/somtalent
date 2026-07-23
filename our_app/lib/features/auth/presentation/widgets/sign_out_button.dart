import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/route_paths.dart';
import '../providers/auth_providers.dart';

/// Top-right "Sign Out" affordance used on every authenticated screen
/// (onboarding onward). Centralized here so the sign-out + explicit
/// navigate-to-Welcome logic lives in exactly one place.
class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      icon: const Icon(Icons.logout_rounded),
      tooltip: 'Sign Out',
      onPressed: () async {
        await ref.read(authControllerProvider.notifier).signOut();
        if (context.mounted) context.go(RoutePaths.welcome);
      },
    );
  }
}
