import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../l10n/l10n.dart';

/// Écran d'accueil affiché brièvement au lancement : « Bonjour » suivi du
/// prénom de l'utilisateur si celui-ci est déjà connu.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.name});

  final String? name;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.hello,
                style: textTheme.displaySmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (name != null && name!.trim().isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  name!,
                  textAlign: TextAlign.center,
                  style: textTheme.headlineMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}