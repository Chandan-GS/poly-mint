import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../data/models/polymer_info.dart';

/// Matte hairline reference guide for the 7 plastic resin codes.
class ResinGuideScreen extends StatelessWidget {
  const ResinGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final all = PolymerCatalog.all;
    return Scaffold(
      appBar: AppBar(title: const Text('Resin guide')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            Text(
              'The seven resin codes PolyMint recognises. Tap any row for '
              'identification cues and prep tips.',
              style: AppType.body.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 18),
            Panel(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < all.length; i++) ...[
                    if (i > 0) const RowDivider(),
                    _ResinRow(polymer: all[i]),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResinRow extends StatefulWidget {
  final PolymerInfo polymer;
  const _ResinRow({required this.polymer});

  @override
  State<_ResinRow> createState() => _ResinRowState();
}

class _ResinRowState extends State<_ResinRow> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.polymer;
    final scheme = Theme.of(context).colorScheme;
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;

    return InkWell(
      onTap: () => setState(() => _open = !_open),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.recessOf(context),
                    border: Border.all(color: scheme.outlineVariant),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    p.resinNumber.toString().padLeft(2, '0'),
                    style: AppType.monoSmall.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: p.color,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${p.shortName} · ${p.fullName}',
                        style: TextStyle(
                          fontFamily: AppType.sans,
                          fontSize: 15.5,
                          fontWeight: FontWeight.w500,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${p.creditRate} cr/kg · ${p.recyclabilityLabel}',
                        style: AppType.monoSmall.copyWith(
                          fontSize: 12.5,
                          color: faint,
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.expand_more_rounded,
                    size: 22,
                    color: faint,
                  ),
                ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: _open
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(62, 0, 16, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.description,
                          style: AppType.caption.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'ITEMS: ${p.commonItems.join(', ')}',
                          style: AppType.monoSmall.copyWith(
                            fontSize: 10.5,
                            color: scheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'CO₂E SAVED: ${Formatters.co2(p.co2SavedPerKg)} / kg',
                          style: AppType.monoSmall.copyWith(
                            fontSize: 10.5,
                            color: AppColors.sageOf(context),
                          ),
                        ),
                        const SizedBox(height: 10),
                        for (final tip in p.tips)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '·  ',
                                  style: TextStyle(color: p.color),
                                ),
                                Expanded(
                                  child: Text(
                                    tip,
                                    style: AppType.caption.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
