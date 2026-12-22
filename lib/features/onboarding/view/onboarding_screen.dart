import 'package:flutter/material.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/services/preferences_service.dart';
import '../../auth/view/auth_gate.dart';

/// Matte obsidian / alabaster onboarding screen. Zero gradients, calm reveal.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  Future<void> _finish(BuildContext context) async {
    await sl<PreferencesService>().setOnboarded();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const AuthGate()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
          child: Column(
            children: [
              const Spacer(),
              StaggerReveal(
                delayMs: 0,
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: scheme.outline,
                    ),
                  ),
                  child: Icon(
                    Icons.change_history_rounded,
                    size: 30,
                    color: sage,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              StaggerReveal(
                delayMs: 90,
                child: Text(
                  'Proof of recovery,\nnot paperwork.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppType.sans,
                    fontSize: 31,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.9,
                    height: 1.16,
                    color: scheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              StaggerReveal(
                delayMs: 170,
                child: Text(
                  'Offline resin recognition paired with calibrated '
                  'verification and transparent recycling credits.',
                  textAlign: TextAlign.center,
                  style: AppType.body.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.55,
                  ),
                ),
              ),
              const Spacer(),
              StaggerReveal(
                delayMs: 250,
                child: FilledButton(
                  onPressed: () => _finish(context),
                  child: const Text('Get started'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
