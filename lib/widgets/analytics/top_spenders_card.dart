import 'package:flutter/material.dart';

import 'package:subbies/models/analytics_summary.dart';
import 'package:subbies/theme/app_theme.dart';
import 'package:subbies/utils/money.dart';
import 'package:subbies/widgets/analytics/analytics_card.dart';

/// Quiet, borderless top-spenders list separated by 1px hairline dividers.
class TopSpendersCard extends StatelessWidget {
  const TopSpendersCard({
    super.key,
    required this.topSpenders,
    required this.combinedShare,
  });

  final List<SpenderItem> topSpenders;
  final double combinedShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);
    final pct = (combinedShare * 100).round();

    return AnalyticsCard(
      title: 'Top spenders',
      subtitle: topSpenders.isEmpty
          ? 'No active recurring charges'
          : 'Top ${topSpenders.length} account for $pct% of monthly spend',
      child: topSpenders.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Add an active subscription to see spend concentration.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.mutedInk,
                ),
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < topSpenders.length; i++) ...[
                  if (i > 0)
                    Divider(height: 24, thickness: 1, color: palette.hairline),
                  _SpenderRow(rank: i + 1, item: topSpenders[i]),
                ],
              ],
            ),
    );
  }
}

class _SpenderRow extends StatelessWidget {
  const _SpenderRow({required this.rank, required this.item});

  final int rank;
  final SpenderItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);
    final sharePct = (item.share * 100).round();

    return Row(
      children: [
        SizedBox(
          width: 22,
          child: Text(
            '$rank',
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.mutedInk,
              fontFeatures: tabularFigures,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.subscription.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                item.subscription.cycle.label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.mutedInk,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${formatCents(item.monthlyCents)}/mo',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w600,
                fontFeatures: tabularFigures,
              ),
            ),
            Text(
              '$sharePct% of total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.mutedInk,
                fontFeatures: tabularFigures,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
