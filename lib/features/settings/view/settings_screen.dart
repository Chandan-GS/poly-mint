import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/services/app_info.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/confidence_calibration.dart';
import '../../../data/services/preferences_service.dart';
import '../../../data/services/transaction_repository.dart';
import '../../auth/view/sign_in_screen.dart';
import '../../guide/view/resin_guide_screen.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
              children: [
                StaggerReveal(
                  delayMs: 0,
                  child: _ProfileHeader(name: state.displayName),
                ),
                const SizedBox(height: 22),

                const StaggerReveal(
                  delayMs: 50,
                  child: SectionLabel('Weight source'),
                ),
                StaggerReveal(
                  delayMs: 80,
                  child: Panel(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _sensorHint(state.sensorMode),
                          style: AppType.caption.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SegmentedToggle<String>(
                          options: const [
                            ('manual', 'Manual'),
                            ('simulated', 'Simulated'),
                            ('ble', 'Sensor'),
                          ],
                          selected: state.sensorMode,
                          onChanged: (v) =>
                              context.read<SettingsCubit>().setSensorMode(v),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                const StaggerReveal(
                  delayMs: 120,
                  child: SectionLabel('Detection'),
                ),
                StaggerReveal(
                  delayMs: 150,
                  child: Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        _SwitchRow(
                          label: 'High-accuracy mode',
                          subtitle: 'Average multiple frames per scan',
                          value: state.highAccuracyMode,
                          onChanged: (v) => context
                              .read<SettingsCubit>()
                              .setHighAccuracyMode(v),
                        ),
                        const RowDivider(),
                        KeyValueRow(
                          label: 'Auto-verify gate',
                          value: Text(
                            '85%',
                            style: AppType.monoBody.copyWith(
                              fontSize: 14,
                              color: sage,
                            ),
                          ),
                        ),
                        const RowDivider(),
                        _CalibrationRow(
                          temperature: state.calibrationTemp,
                          onChanged: (v) => context
                              .read<SettingsCubit>()
                              .setCalibrationTemp(v),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                const StaggerReveal(
                  delayMs: 190,
                  child: SectionLabel('Appearance'),
                ),
                StaggerReveal(
                  delayMs: 220,
                  child: Panel(
                    padding: const EdgeInsets.all(14),
                    child: SegmentedToggle<ThemeMode>(
                      options: const [
                        (ThemeMode.dark, 'Dark'),
                        (ThemeMode.system, 'Auto'),
                        (ThemeMode.light, 'Light'),
                      ],
                      selected: state.themeMode,
                      onChanged: (m) =>
                          context.read<SettingsCubit>().setThemeMode(m),
                    ),
                  ),
                ),
                const SizedBox(height: 22),

                const StaggerReveal(
                  delayMs: 250,
                  child: SectionLabel('Sync & Account'),
                ),
                StaggerReveal(
                  delayMs: 280,
                  child: Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        KeyValueRow(
                          label: 'Resin guide',
                          value: const SizedBox.shrink(),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ResinGuideScreen(),
                            ),
                          ),
                        ),
                        const RowDivider(),
                        const _SyncRow(),
                        const RowDivider(),
                        const _AccountRow(),
                        const RowDivider(),
                        KeyValueRow(
                          label: 'PolyMint',
                          value: Text(
                            'v${sl<AppInfo>().version}',
                            style: AppType.monoSmall.copyWith(
                              fontSize: 13,
                              color: faint,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static String _sensorHint(String mode) => switch (mode) {
    'simulated' => 'Simulates a steady reading for hardware-free testing.',
    'ble' => 'Connects to a Bluetooth load-cell scale over BLE.',
    _ => 'Enter the batch weight manually after each photo.',
  };
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  const _ProfileHeader({required this.name});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;
    final user = sl<AuthService>().currentUser;
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';

    return Panel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.recessOf(context),
              shape: BoxShape.circle,
              border: Border.all(color: scheme.outline),
            ),
            child: Text(
              initial,
              style: TextStyle(
                fontFamily: AppType.sans,
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: scheme.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontFamily: AppType.sans,
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  user?.email ?? 'Local contributor',
                  overflow: TextOverflow.ellipsis,
                  style: AppType.monoSmall.copyWith(
                    fontSize: 12.5,
                    color: faint,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _editName(context, name),
            child: Text(
              'EDIT',
              style: AppType.monoSmall.copyWith(
                fontSize: 12,
                letterSpacing: 1.1,
                color: sage,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _editName(BuildContext context, String current) async {
    final controller = TextEditingController(text: current);
    final cubit = context.read<SettingsCubit>();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Display name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(hintText: 'Your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) cubit.setDisplayName(result);
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow();

  @override
  Widget build(BuildContext context) {
    final sage = AppColors.sageOf(context);
    return StreamBuilder<User?>(
      stream: sl<AuthService>().authStateChanges(),
      builder: (context, snap) {
        final user = snap.data ?? sl<AuthService>().currentUser;
        if (user == null) {
          return KeyValueRow(
            label: 'Sign in with Google',
            value: Text(
              'CONNECT',
              style: AppType.monoSmall.copyWith(
                fontSize: 11.5,
                letterSpacing: 1.0,
                color: sage,
              ),
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SignInScreen(allowSkip: false),
              ),
            ),
          );
        }
        return KeyValueRow(
          label: 'Sign out',
          value: Text(
            'DISCONNECT',
            style: AppType.monoSmall.copyWith(
              fontSize: 11.5,
              letterSpacing: 1.0,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          onTap: () async {
            await sl<AuthService>().signOut();
            await sl<PreferencesService>().clearIdentity();
          },
        );
      },
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchRow({
    required this.label,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppType.body.copyWith(
                      fontWeight: FontWeight.w500,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppType.caption.copyWith(
                      fontSize: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 40,
              height: 22,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: AppColors.recessOf(context),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: value ? scheme.onSurface : scheme.outline,
                ),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: value ? sage : scheme.onSurfaceVariant,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalibrationRow extends StatelessWidget {
  final double temperature;
  final ValueChanged<double> onChanged;
  const _CalibrationRow({
    required this.temperature,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    final modeLabel = temperature <= 1.15
        ? 'Raw'
        : temperature >= 3.5
        ? 'Strict'
        : 'Balanced';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Confidence calibration',
                      style: AppType.body.copyWith(
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '1.0 = raw model score · '
                      '${ConfidenceCalibration.polymer7V2Temperature.toStringAsFixed(2)} = strict',
                      style: AppType.caption.copyWith(
                        fontSize: 13,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'T=${temperature.toStringAsFixed(2)} · $modeLabel',
                style: AppType.monoSmall.copyWith(
                  fontSize: 12,
                  color: sage,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: sage,
              inactiveTrackColor: AppColors.trackOf(context),
              thumbColor: sage,
              trackHeight: 3,
            ),
            child: Slider(
              min: 1.0,
              max: 5.0,
              divisions: 40,
              value: temperature.clamp(1.0, 5.0),
              onChanged: onChanged,
            ),
          ),
          SegmentedToggle<double>(
            options: const [
              (1.0, 'Raw'),
              (2.0, 'Balanced'),
              (ConfidenceCalibration.polymer7V2Temperature, 'Strict'),
            ],
            selected: temperature <= 1.15
                ? 1.0
                : temperature >= 3.5
                ? ConfidenceCalibration.polymer7V2Temperature
                : 2.0,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SyncRow extends StatefulWidget {
  const _SyncRow();
  @override
  State<_SyncRow> createState() => _SyncRowState();
}

class _SyncRowState extends State<_SyncRow> {
  bool _syncing = false;

  @override
  Widget build(BuildContext context) {
    final pending = sl<TransactionRepository>().pendingCount;
    final sage = AppColors.sageOf(context);
    return KeyValueRow(
      label: 'Offline queue',
      value: _syncing
          ? const SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(strokeWidth: 1.8),
            )
          : pending > 0
          ? Text(
              'SYNC $pending',
              style: AppType.monoSmall.copyWith(
                fontSize: 11.5,
                letterSpacing: 1.0,
                color: AppColors.review,
              ),
            )
          : Text(
              'SYNCED',
              style: AppType.monoSmall.copyWith(
                fontSize: 11.5,
                letterSpacing: 1.0,
                color: sage,
              ),
            ),
      onTap: pending > 0 && !_syncing ? _sync : null,
    );
  }

  Future<void> _sync() async {
    setState(() => _syncing = true);
    final synced = await sl<TransactionRepository>().flushQueue();
    if (!mounted) return;
    setState(() => _syncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          synced > 0
              ? 'Synced $synced batch${synced == 1 ? '' : 'es'}.'
              : 'Nothing synced — check your connection.',
        ),
      ),
    );
  }
}
