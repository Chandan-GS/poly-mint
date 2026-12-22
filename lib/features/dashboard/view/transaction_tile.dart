import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_type.dart';
import '../../../core/utils/formatters.dart';
import '../../../data/models/polymer_info.dart';
import '../../../data/models/waste_transaction.dart';

/// Clean hairline row used inside a grouped [Panel].
/// When [expandable] is true (Log screen), tapping smoothly expands
/// confidence, SHA-256 hash snippet, and cloud sync details.
class TransactionTile extends StatefulWidget {
  final WasteTransaction txn;
  final bool expandable;

  const TransactionTile({
    super.key,
    required this.txn,
    this.expandable = false,
  });

  @override
  State<TransactionTile> createState() => _TransactionTileState();
}

class _TransactionTileState extends State<TransactionTile> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final txn = widget.txn;
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final faint = isDark ? AppColors.faintDark : AppColors.faint;
    final sage = AppColors.sageOf(context);
    final polymer = PolymerCatalog.lookup(txn.polymerCode);

    final pending = txn.status == TransactionStatus.pendingSync;
    final flagged = txn.status == TransactionStatus.flagged;
    final review = txn.verification == VerificationMethod.manualReview;

    final Color dotColor;
    final String statusLabel;
    if (pending) {
      dotColor = AppColors.review;
      statusLabel = 'Queued';
    } else if (flagged || review) {
      dotColor = AppColors.review;
      statusLabel = 'Review';
    } else {
      dotColor = sage;
      statusLabel = 'Verified';
    }

    final hashRaw = txn.popp?['payloadSha256']?.toString() ?? txn.id;
    final hashShort = hashRaw.length > 8
        ? '${hashRaw.substring(0, 4)}…${hashRaw.substring(hashRaw.length - 4)}'
        : hashRaw;
    final confPct = (txn.confidence * 100).round();

    return InkWell(
      onTap: widget.expandable
          ? () => setState(() => _expanded = !_expanded)
          : null,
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
                    polymer.resinNumber.toString().padLeft(2, '0'),
                    style: AppType.monoSmall.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: polymer.color,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            polymer.shortName,
                            style: TextStyle(
                              fontFamily: AppType.sans,
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            Formatters.weight(txn.weightKg),
                            style: AppType.monoSmall.copyWith(
                              fontSize: 13.5,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: dotColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '$statusLabel · ${Formatters.relative(txn.timestamp)}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppType.sans,
                                fontSize: 12.5,
                                color: faint,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '+${Formatters.credits(txn.creditsMinted)}',
                      style: AppType.monoBody.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurface,
                      ),
                    ),
                    Text(
                      'cr',
                      style: AppType.monoSmall.copyWith(
                        fontSize: 11.5,
                        color: faint,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (widget.expandable)
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: _expanded
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(62, 0, 16, 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: _MetaCell(
                              label: 'CONFIDENCE',
                              value: '$confPct%',
                            ),
                          ),
                          Expanded(
                            child: _MetaCell(label: 'HASH', value: hashShort),
                          ),
                          Expanded(
                            child: _MetaCell(
                              label: 'CLOUD',
                              value: txn.isLocalOnly ? 'Queued' : 'Synced',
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

class _MetaCell extends StatelessWidget {
  final String label;
  final String value;
  const _MetaCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final faint = Theme.of(context).brightness == Brightness.dark
        ? AppColors.faintDark
        : AppColors.faint;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppType.monoSmall.copyWith(
            fontSize: 10,
            letterSpacing: 1.0,
            color: faint,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: AppType.monoSmall.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: scheme.onSurface,
          ),
        ),
      ],
    );
  }
}
