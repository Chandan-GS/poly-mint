import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/impact_stats.dart';
import '../../../data/models/polymer_info.dart';
import '../../../data/services/preferences_service.dart';
import '../../../data/services/transaction_repository.dart';
import '../../settings/cubit/settings_cubit.dart';
import '../cubit/dashboard_cubit.dart';
import 'transaction_tile.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onScanRequested;
  const DashboardScreen({super.key, required this.onScanRequested});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DashboardCubit(
        sl<TransactionRepository>(),
        sl<PreferencesService>().userId,
      ),
      child: _DashboardView(onScanRequested: onScanRequested),
    );
  }
}

class _DashboardView extends StatelessWidget {
  final VoidCallback onScanRequested;
  const _DashboardView({required this.onScanRequested});

  @override
  Widget build(BuildContext context) {
    final name = context.select((SettingsCubit c) => c.state.displayName);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) {
            if (state.status == DashboardStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            final s = state.userStats;
            return RefreshIndicator(
              onRefresh: () async =>
                  Future.delayed(const Duration(milliseconds: 350)),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  StaggerReveal(
                    delayMs: 0,
                    child: _TopBar(
                      name: name,
                      pendingCount: state.pendingCount,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (state.pendingCount > 0) ...[
                    StaggerReveal(
                      delayMs: 40,
                      child: _PendingBanner(count: state.pendingCount),
                    ),
                    const SizedBox(height: 10),
                  ],
                  StaggerReveal(
                    delayMs: 60,
                    child: _HeroRingCard(stats: s),
                  ),
                  const SizedBox(height: 10),
                  StaggerReveal(
                    delayMs: 120,
                    child: _TripleMetricPanel(stats: s),
                  ),
                  if (s.scanCount > 0) ...[
                    const SizedBox(height: 10),
                    StaggerReveal(
                      delayMs: 180,
                      child: _SevenDaySparklineCard(stats: s),
                    ),
                    const SizedBox(height: 10),
                    StaggerReveal(
                      delayMs: 230,
                      child: _MaterialCompositionCard(stats: s),
                    ),
                  ],
                  const SizedBox(height: 22),
                  StaggerReveal(
                    delayMs: 270,
                    child: SectionLabel(
                      'Recent activity',
                      trailing: state.recent.isEmpty
                          ? null
                          : Text(
                              '${s.scanCount} TOTAL',
                              style: AppType.monoSmall.copyWith(
                                fontSize: 10,
                                letterSpacing: 1.0,
                                color: AppColors.sageOf(context),
                              ),
                            ),
                    ),
                  ),
                  StaggerReveal(
                    delayMs: 310,
                    child: state.recent.isEmpty
                        ? _FirstScanPrompt(onScan: onScanRequested)
                        : Panel(
                            padding: EdgeInsets.zero,
                            child: Column(
                              children: [
                                for (var i = 0; i < state.recent.length; i++) ...[
                                  if (i > 0) const RowDivider(),
                                  TransactionTile(txn: state.recent[i]),
                                ],
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(height: 22),
                  StaggerReveal(
                    delayMs: 350,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionLabel('Global exchange'),
                        _GlobalExchangePanel(stats: state.globalStats),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String name;
  final int pendingCount;
  const _TopBar({required this.name, required this.pendingCount});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'P';
    final statusColor = pendingCount > 0 ? AppColors.review : sage;
    final statusText = pendingCount > 0 ? 'QUEUED' : 'SYNCED';

    return Row(
      children: [
        Text(
          'POLYMINT',
          style: TextStyle(
            fontFamily: AppType.sans,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 2.2,
            color: scheme.onSurface,
          ),
        ),
        const Spacer(),
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          statusText,
          style: AppType.monoSmall.copyWith(
            fontSize: 11.5,
            letterSpacing: 1.1,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.surface,
            shape: BoxShape.circle,
            border: Border.all(color: scheme.outline),
          ),
          child: Text(
            initial,
            style: TextStyle(
              fontFamily: AppType.sans,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroRingCard extends StatelessWidget {
  final ImpactStats stats;
  const _HeroRingCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;

    // Gentle target scale so ring feels meaningful even on early accounts.
    final goal = math.max(10.0, ((stats.totalCredits / 100).ceil() * 100.0));
    final progress = stats.totalCredits <= 0
        ? 0.0
        : (stats.totalCredits / goal).clamp(0.08, 1.0);

    return Panel(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Column(
        children: [
          RecoveryRing(
            progress: progress,
            size: 212,
            strokeWidth: 6,
            color: sage,
            center: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: stats.totalCredits),
              duration: const Duration(milliseconds: 850),
              curve: Curves.easeOutCubic,
              builder: (_, val, _) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'CREDITS MINTED',
                    style: AppType.monoSmall.copyWith(
                      fontSize: 11,
                      letterSpacing: 1.2,
                      color: faint,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    val >= 100 ? val.toStringAsFixed(1) : val.toStringAsFixed(2),
                    style: TextStyle(
                      fontFamily: AppType.mono,
                      fontSize: 44,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -1.4,
                      height: 1.0,
                      color: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    stats.scanCount > 0 ? 'ACTIVE LEDGER' : 'READY TO SCAN',
                    style: AppType.monoSmall.copyWith(
                      fontSize: 11,
                      letterSpacing: 1.1,
                      color: sage,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                Formatters.weight(stats.totalWeightKg),
                style: AppType.monoSmall.copyWith(
                  fontSize: 13.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(color: faint, shape: BoxShape.circle),
                ),
              ),
              Text(
                '${Formatters.co2(stats.totalCo2SavedKg)} CO₂e',
                style: AppType.monoSmall.copyWith(
                  fontSize: 13.5,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TripleMetricPanel extends StatelessWidget {
  final ImpactStats stats;
  const _TripleMetricPanel({required this.stats});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final top = stats.topPolymerCode;
    Widget vdiv() => Container(
      width: 1,
      height: 30,
      color: scheme.outlineVariant,
    );

    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 6),
      child: Row(
        children: [
          Expanded(
            child: Metric(
              label: 'Batches',
              value: '${stats.scanCount}',
              valueStyle: AppType.metricM.copyWith(fontSize: 21),
              align: CrossAxisAlignment.center,
            ),
          ),
          vdiv(),
          Expanded(
            child: Metric(
              label: 'CO₂e',
              value: Formatters.compact(stats.totalCo2SavedKg),
              unit: 'kg',
              valueStyle: AppType.metricM.copyWith(fontSize: 21),
              align: CrossAxisAlignment.center,
            ),
          ),
          vdiv(),
          Expanded(
            child: Metric(
              label: 'Top resin',
              value: top == null ? '—' : PolymerCatalog.lookup(top).shortName,
              valueStyle: AppType.metricM.copyWith(fontSize: 21),
              align: CrossAxisAlignment.center,
            ),
          ),
        ],
      ),
    );
  }
}

class _SevenDaySparklineCard extends StatelessWidget {
  final ImpactStats stats;
  const _SevenDaySparklineCard({required this.stats});

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = List.generate(
      7,
      (i) => today.subtract(Duration(days: 6 - i)),
    );
    final values = days.map((d) => stats.weightByDay[d] ?? 0.0).toList();
    var peakIdx = 0;
    var peakVal = 0.0;
    for (var i = 0; i < values.length; i++) {
      if (values[i] > peakVal) {
        peakVal = values[i];
        peakIdx = i;
      }
    }

    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 13),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '7-DAY RECOVERY',
                style: AppType.monoSmall.copyWith(
                  fontSize: 11.5,
                  letterSpacing: 1.2,
                  color: faint,
                ),
              ),
              Text(
                peakVal > 0
                    ? '${Formatters.weight(peakVal)} peak'
                    : 'No scans this week',
                style: AppType.monoSmall.copyWith(
                  fontSize: 13,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RecoverySparkline(
            values: values,
            peakIndex: peakIdx,
            color: sage,
            height: 54,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < days.length; i++)
                Expanded(
                  child: Text(
                    _letters[days[i].weekday - 1],
                    textAlign: TextAlign.center,
                    style: AppType.monoSmall.copyWith(
                      fontSize: 11.5,
                      color: (peakVal > 0 && i == peakIdx) ? sage : faint,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MaterialCompositionCard extends StatelessWidget {
  final ImpactStats stats;
  const _MaterialCompositionCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;

    final entries = stats.weightByPolymer.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (s, e) => s + e.value);
    if (total <= 0) return const SizedBox.shrink();

    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'MATERIAL COMPOSITION',
                style: AppType.monoSmall.copyWith(
                  fontSize: 11.5,
                  letterSpacing: 1.2,
                  color: faint,
                ),
              ),
              Text(
                '${entries.length} RESIN${entries.length == 1 ? '' : 'S'}',
                style: AppType.monoSmall.copyWith(
                  fontSize: 11.5,
                  letterSpacing: 1.0,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 4,
              child: Row(
                children: [
                  for (var i = 0; i < entries.length; i++) ...[
                    if (i > 0) const SizedBox(width: 3),
                    Expanded(
                      flex: math.max(1, ((entries[i].value / total) * 100).round()),
                      child: Container(
                        color: PolymerCatalog.lookup(entries[i].key).color,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              for (final e in entries)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: PolymerCatalog.lookup(e.key).color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${PolymerCatalog.lookup(e.key).shortName} '
                      '${((e.value / total) * 100).round()}%',
                      style: AppType.monoSmall.copyWith(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  final int count;
  const _PendingBanner({required this.count});

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      border: AppColors.review.withValues(alpha: 0.4),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: AppColors.review,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$count batch${count == 1 ? '' : 'es'} queued locally — '
              'will sync when online.',
              style: AppType.caption.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FirstScanPrompt extends StatelessWidget {
  final VoidCallback onScan;
  const _FirstScanPrompt({required this.onScan});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Panel(
      padding: const EdgeInsets.all(22),
      child: Column(
        children: [
          Text(
            'No batches yet',
            style: AppType.heading.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Scan your first plastic item to verify its resin and mint '
            'credits.',
            textAlign: TextAlign.center,
            style: AppType.caption.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onScan,
            child: const Text('Start scan'),
          ),
        ],
      ),
    );
  }
}

class _GlobalExchangePanel extends StatelessWidget {
  final ImpactStats stats;
  const _GlobalExchangePanel({required this.stats});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget vdiv() => Container(
      width: 1,
      height: 28,
      color: scheme.outlineVariant,
    );
    return Panel(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 6),
      child: Row(
        children: [
          Expanded(
            child: Metric(
              label: 'Credits',
              value: Formatters.compact(stats.totalCredits),
              valueStyle: AppType.metricM.copyWith(fontSize: 17),
              align: CrossAxisAlignment.center,
            ),
          ),
          vdiv(),
          Expanded(
            child: Metric(
              label: 'Mass',
              value: Formatters.compact(stats.totalWeightKg),
              unit: 'kg',
              valueStyle: AppType.metricM.copyWith(fontSize: 17),
              align: CrossAxisAlignment.center,
            ),
          ),
          vdiv(),
          Expanded(
            child: Metric(
              label: 'Batches',
              value: '${stats.scanCount}',
              valueStyle: AppType.metricM.copyWith(fontSize: 17),
              align: CrossAxisAlignment.center,
            ),
          ),
        ],
      ),
    );
  }
}
