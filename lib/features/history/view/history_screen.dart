import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injector.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/polymer_info.dart';
import '../../../data/services/preferences_service.dart';
import '../../../data/services/transaction_repository.dart';
import '../../dashboard/view/transaction_tile.dart';
import '../cubit/history_cubit.dart';

class HistoryScreen extends StatelessWidget {
  final VoidCallback onScanRequested;
  const HistoryScreen({super.key, required this.onScanRequested});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HistoryCubit(
        sl<TransactionRepository>(),
        sl<PreferencesService>().userId,
      ),
      child: _HistoryView(onScanRequested: onScanRequested),
    );
  }
}

class _HistoryView extends StatelessWidget {
  final VoidCallback onScanRequested;
  const _HistoryView({required this.onScanRequested});

  @override
  Widget build(BuildContext context) {
    final sage = AppColors.sageOf(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: BlocBuilder<HistoryCubit, HistoryState>(
              builder: (_, state) {
                if (state.all.isEmpty) return const SizedBox.shrink();
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: sage,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${state.all.length} TOTAL',
                      style: AppType.monoSmall.copyWith(
                        fontSize: 11.5,
                        letterSpacing: 1.1,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<HistoryCubit, HistoryState>(
          builder: (context, state) {
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.all.isEmpty) {
              return EmptyState(
                icon: Icons.notes_rounded,
                title: 'No batches yet',
                message:
                    'Once you scan and mint, every verified batch is logged '
                    'here.',
                action: SizedBox(
                  width: 180,
                  child: FilledButton(
                    onPressed: onScanRequested,
                    child: const Text('Start scan'),
                  ),
                ),
              );
            }
            return Column(
              children: [
                _FilterBar(state: state),
                Expanded(
                  child: state.visible.isEmpty
                      ? Center(
                          child: Text(
                            'No matching batches.',
                            style: AppType.body.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
                          children: [
                            StaggerReveal(
                              child: Panel(
                                padding: EdgeInsets.zero,
                                child: Column(
                                  children: [
                                    for (var i = 0;
                                        i < state.visible.length;
                                        i++) ...[
                                      if (i > 0) const RowDivider(),
                                      TransactionTile(
                                        txn: state.visible[i],
                                        expandable: true,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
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

class _FilterBar extends StatelessWidget {
  final HistoryState state;
  const _FilterBar({required this.state});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
        children: [
          _FilterPill(
            label: 'ALL',
            selected: state.filter == null,
            onTap: () => context.read<HistoryCubit>().setFilter(null),
          ),
          for (final code in state.availableCodes)
            _FilterPill(
              label: PolymerCatalog.lookup(code).shortName.toUpperCase(),
              selected: state.filter == code,
              onTap: () => context.read<HistoryCubit>().setFilter(code),
            ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: selected ? scheme.onSurface : Colors.transparent,
            border: Border.all(
              color: selected ? scheme.onSurface : scheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: AppType.monoSmall.copyWith(
              fontSize: 12,
              letterSpacing: 0.8,
              color: selected ? scheme.surface : scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
