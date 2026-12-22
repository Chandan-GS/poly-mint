import 'package:flutter/material.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/preferences_service.dart';
import '../../home/view/home_shell.dart';

/// Matte Dark Luxury Google sign-in screen. Zero gradients.
class SignInScreen extends StatefulWidget {
  final bool allowSkip;
  const SignInScreen({super.key, this.allowSkip = true});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _busy = false;

  Future<void> _google() async {
    setState(() => _busy = true);
    try {
      final user = await sl<AuthService>().signInWithGoogle();
      if (user == null) {
        if (mounted) setState(() => _busy = false);
        return; // cancelled
      }
      await sl<PreferencesService>().bindIdentity(
        uid: user.uid,
        name: user.displayName,
        photo: user.photoURL,
      );
      if (!mounted) return;
      if (Navigator.canPop(context)) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      final msg = e.toString();
      final hint = (msg.contains('10') || msg.contains('DEVELOPER_ERROR'))
          ? 'Sign-in isn\'t configured yet — add this app\'s SHA-1 in Firebase.'
          : 'Sign-in failed. Please try again.';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(hint)));
    }
  }

  Future<void> _skip() async {
    await sl<PreferencesService>().setAuthSkipped(true);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 28),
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
                delayMs: 80,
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
                delayMs: 150,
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
                delayMs: 220,
                child: _GoogleButton(
                  busy: _busy,
                  onPressed: _busy ? null : _google,
                ),
              ),
              if (widget.allowSkip) ...[
                const SizedBox(height: 6),
                StaggerReveal(
                  delayMs: 270,
                  child: TextButton(
                    onPressed: _busy ? null : _skip,
                    child: Text(
                      'Continue without an account',
                      style: TextStyle(
                        fontFamily: AppType.sans,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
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

class _GoogleButton extends StatelessWidget {
  final bool busy;
  final VoidCallback? onPressed;
  const _GoogleButton({required this.busy, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? AppColors.paperDark : const Color(0xFFF8F8F6);

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        child: busy
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: fg),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'G',
                    style: AppType.monoBody.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: isDark ? AppColors.paperDark : Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      'Continue with Google',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppType.sans,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.paperDark : Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
