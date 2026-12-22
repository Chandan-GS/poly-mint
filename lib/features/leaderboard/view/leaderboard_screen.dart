import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/leaderboard_entry.dart';
import '../../../data/services/preferences_service.dart';
import '../../../data/services/transaction_repository.dart';
import '../cubit/leaderboard_cubit.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LeaderboardCubit(sl<TransactionRepository>()),
      child: const _LeaderboardView(),
    );
  }
}

class _LeaderboardView extends StatelessWidget {
  const _LeaderboardView();

  @override
  Widget build(BuildContext context) {
    final myId = sl<PreferencesService>().userId;
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ranks'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Text(
                'MONTHLY',
                style: AppType.monoSmall.copyWith(
                  fontSize: 11.5,
                  letterSpacing: 1.3,
                  color: faint,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<LeaderboardCubit, LeaderboardState>(
          builder: (context, state) {
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.entries.isEmpty) {
              return const EmptyState(
                icon: Icons.bar_chart_rounded,
                title: 'No rankings yet',
                message: 'Mint the first credits to appear on the exchange '
                    'standings.',
              );
            }
            final me = state.entries
                .where((e) => e.userId == myId)
                .firstOrNull;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
              children: [
                if (me != null) ...[
                  StaggerReveal(
                    delayMs: 0,
                    child: _YourStandingCard(
                      me: me,
                      total: state.entries.length,
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
                StaggerReveal(
                  delayMs: 60,
                  child: const SectionLabel(
                    'Standings',
                    trailing: Text(
                      'CREDITS',
                      style: TextStyle(
                        fontFamily: AppType.mono,
                        fontSize: 9.5,
                        letterSpacing: 1.2,
                        color: AppColors.faintDark,
                      ),
                    ),
                  ),
                ),
                StaggerReveal(
                  delayMs: 120,
                  child: Panel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < state.entries.length; i++) ...[
                          if (i > 0) const RowDivider(),
                          _StandingRow(
                            entry: state.entries[i],
                            isMe: state.entries[i].userId == myId,
                          ),
                        ],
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
}

class _YourStandingCard extends StatelessWidget {
  final LeaderboardEntry me;
  final int total;
  const _YourStandingCard({required this.me, required this.total});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;
    final pct = ((total - me.rank + 1) / total).clamp(0.05, 1.0);
    final topPct = ((me.rank / total) * 100).ceil().clamp(1, 100);

    return Panel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'YOUR STANDING',
                style: AppType.monoSmall.copyWith(
                  fontSize: 11.5,
                  letterSpacing: 1.2,
                  color: faint,
                ),
              ),
              Text(
                'TOP $topPct%',
                style: AppType.monoSmall.copyWith(
                  fontSize: 11.5,
                  letterSpacing: 1.1,
                  color: sage,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              text: '#${me.rank}',
              style: TextStyle(
                fontFamily: AppType.mono,
                fontSize: 36,
                fontWeight: FontWeight.w400,
                letterSpacing: -1.0,
                color: scheme.onSurface,
              ),
              children: [
                TextSpan(
                  text: '  of $total',
                  style: AppType.monoBody.copyWith(
                    fontSize: 14,
                    color: faint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: pct),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, val, _) => LinearProgressIndicator(
                value: val,
                minHeight: 4,
                backgroundColor: AppColors.trackOf(context),
                color: sage,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StandingRow extends StatelessWidget {
  final LeaderboardEntry entry;
  final bool isMe;
  const _StandingRow({required this.entry, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final sage = AppColors.sageOf(context);
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;

    final rankColor = switch (entry.rank) {
      1 => AppColors.champagneOf(context),
      2 => AppColors.silver,
      3 => AppColors.bronze,
      _ => faint,
    };

    return Container(
      color: isMe ? AppColors.recessOf(context) : Colors.transparent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              entry.rank.toString().padLeft(2, '0'),
              style: AppType.monoSmall.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: rankColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.userName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppType.sans,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurface,
                        ),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 8),
                      Text(
                        'YOU',
                        style: AppType.monoSmall.copyWith(
                          fontSize: 10.5,
                          letterSpacing: 1.0,
                          color: sage,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${Formatters.compact(entry.totalWeightKg)} kg · '
                  '${entry.scanCount} batches',
                  style: AppType.monoSmall.copyWith(
                    fontSize: 12.5,
                    color: faint,
                  ),
                ),
              ],
            ),
          ),
          Text(
            Formatters.credits(entry.totalCredits),
            style: AppType.monoBody.copyWith(
              fontSize: 15.5,
              fontWeight: FontWeight.w500,
              color: isMe ? sage : scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
