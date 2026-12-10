import 'dart:async';

import 'package:astralia/app/theme/app_theme.dart';
import 'package:astralia/core/widgets/cosmic_background.dart';
import 'package:astralia/shared/providers/profile_provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 850), () {
      if (!mounted) return;
      context.go(ref.read(profileProvider).onboarded ? '/' : '/onboarding');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CosmicBackground(
      child: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                    Icons.nights_stay_rounded,
                    color: AppColors.goldLight,
                    size: 106,
                  )
                  .animate()
                  .fadeIn(duration: 650.ms)
                  .scale(begin: const Offset(.8, .8), end: const Offset(1, 1)),
              const SizedBox(height: 24),
              Text(
                'Astralia',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: AppColors.goldLight,
                  fontSize: 42,
                  letterSpacing: 2,
                ),
              ).animate().fadeIn(delay: 150.ms, duration: 600.ms),
              const SizedBox(height: 14),
              Text(
                'Nova Force Developers',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: AppColors.muted, letterSpacing: 1.5),
              ).animate().fadeIn(delay: 350.ms, duration: 500.ms),
            ],
          ),
        ),
      ),
    ),
  );
}
