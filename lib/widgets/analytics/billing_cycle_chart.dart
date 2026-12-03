import 'package:flutter/material.dart';

import 'package:subbies/models/analytics_summary.dart';
import 'package:subbies/models/subscription.dart';
import 'package:subbies/theme/app_theme.dart';
import 'package:subbies/utils/money.dart';
import 'package:subbies/widgets/analytics/analytics_card.dart';

/// Sleek horizontal segmented bar (8px height, 4px radius, 2px gaps) in 3 tonal
/// Espresso/Warm Sand shades with an inline legend underneath.
class BillingCycleBreakdownCard extends StatelessWidget {
  const BillingCycleBreakdownCard({
    super.key,
    required this.cycles,
    required this.yearlyTotalCents,
  });

  final List<CycleSpend> cycles;
  final int yearlyTotalCents;

  Color _toneFor(BillingCycle cycle, AnalyticsPalette palette) =>
      switch (cycle) {
        BillingCycle.monthly => palette.cycleTones[0],
        BillingCycle.yearly => palette.cycleTones[1],
        BillingCycle.weekly => palette.cycleTones[2],
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);

    final activeSegments = cycles.where((c) => c.yearlyCents > 0).toList();

    return AnalyticsCard(
      title: 'Billing cycle split',
      subtitle: 'Annualized spend by plan cadence',
      trailing: yearlyTotalCents > 0
          ? Text(
              '${formatCents(yearlyTotalCents)}/yr',
              style: theme.textTheme.titleSmall?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w700,
                fontFeatures: tabularFigures,
              ),
            )
          : null,
      child: yearlyTotalCents == 0
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No active billing cycles yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.mutedInk,
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 8,
                  child: Row(
                    children: [
                      for (var i = 0; i < activeSegments.length; i++) ...[
                        if (i > 0) const SizedBox(width: 2),
                        Expanded(
                          flex: activeSegments[i].yearlyCents,
                          child: Container(
                            decoration: BoxDecoration(
                              color: _toneFor(activeSegments[i].cycle, palette),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 20,
                  runSpacing: 12,
                  children: [
                    for (final item in cycles)
                      _CycleLegendItem(
                        item: item,
                        color: _toneFor(item.cycle, palette),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _CycleLegendItem extends StatelessWidget {
  const _CycleLegendItem({required this.item, required this.color});

  final CycleSpend item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);
    final pct = (item.fraction * 100).round();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.cycle.label} · $pct%',
              style: theme.textTheme.bodySmall?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w600,
                fontFeatures: tabularFigures,
              ),
            ),
            Text(
              '${formatCents(item.yearlyCents)}/yr · '
              '${item.count} ${item.count == 1 ? 'plan' : 'plans'}',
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
