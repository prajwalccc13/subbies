import 'package:flutter/material.dart';

import 'package:subbies/models/analytics_summary.dart';
import 'package:subbies/theme/app_theme.dart';
import 'package:subbies/utils/money.dart';
import 'package:subbies/widgets/analytics/analytics_card.dart';

/// Minimalist KPI grid: muted sentence-case label, tabular figure, and at most
/// one quiet secondary line. No icons, badges, or tinted fills.
class AnalyticsKpiGrid extends StatelessWidget {
  const AnalyticsKpiGrid({
    super.key,
    required this.summary,
    required this.columns,
  });

  final AnalyticsSummary summary;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final priciest = summary.mostExpensive;
    final items = <_KpiItem>[
      _KpiItem(
        label: 'Monthly spend',
        value: formatCents(summary.monthlySpendCents),
        detail: '${formatCents(summary.yearlySpendCents)}/yr · '
            '${summary.activeCount} active',
      ),
      _KpiItem(
        label: 'Average per active',
        value: summary.activeCount > 0
            ? '${formatCents(summary.averageMonthlyCents)}/mo'
            : '—',
        detail: summary.activeCount > 0
            ? '${summary.activeCount} '
                '${summary.activeCount == 1 ? 'subscription' : 'subscriptions'}'
            : 'No active charges',
      ),
      _KpiItem(
        label: 'Most expensive',
        value: priciest != null ? '${formatCents(priciest.monthlyCents)}/mo' : '—',
        detail: priciest?.subscription.name ?? 'No active charges',
      ),
      _KpiItem(
        label: 'Saved by pausing',
        value: '${formatCents(summary.pausedMonthlySavingsCents)}/mo',
        detail: summary.pausedCount > 0
            ? '${formatCents(summary.pausedYearlySavingsCents)}/yr · '
                '${summary.pausedCount} paused'
            : 'Nothing paused',
      ),
      _KpiItem(
        label: 'Next 30 days',
        value: formatCents(summary.upcoming30DaysCents),
        detail: summary.upcoming30DaysChargeCount == 0
            ? 'No charges due'
            : '${summary.upcoming30DaysChargeCount} '
                '${summary.upcoming30DaysChargeCount == 1 ? 'charge' : 'charges'} due',
      ),
      _KpiItem(
        label: 'Trial exposure',
        value: '${formatCents(summary.trialExposureMonthlyCents)}/mo',
        detail: summary.activeTrialCount == 0
            ? 'No running trials'
            : '${summary.activeTrialCount} '
                '${summary.activeTrialCount == 1 ? 'trial' : 'trials'} if kept',
        highlightValue: summary.activeTrialCount > 0,
      ),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      final slice = items.skip(i).take(columns).toList();
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < columns; j++) ...[
                if (j > 0) const SizedBox(width: 12),
                Expanded(
                  child: j < slice.length
                      ? _KpiCard(item: slice[j])
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
      if (i + columns < items.length) {
        rows.add(const SizedBox(height: 12));
      }
    }

    return Column(children: rows);
  }
}

class _KpiItem {
  const _KpiItem({
    required this.label,
    required this.value,
    required this.detail,
    this.highlightValue = false,
  });

  final String label;
  final String value;
  final String detail;
  final bool highlightValue;
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.item});

  final _KpiItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.cardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.hairline, width: 1),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            item.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.mutedInk,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              color: item.highlightValue ? palette.accent : palette.ink,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              fontFeatures: tabularFigures,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.detail,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: palette.mutedInk,
              fontFeatures: tabularFigures,
            ),
          ),
        ],
      ),
    );
  }
}
