import 'package:flutter/material.dart';

import 'package:subbies/models/analytics_summary.dart';
import 'package:subbies/theme/app_theme.dart';
import 'package:subbies/utils/money.dart';
import 'package:subbies/widgets/analytics/analytics_card.dart';

/// Monochromatic horizontal category spend list (label + amount on top, thin
/// 6px progress bar underneath in Espresso Brown / Warm Taupe tones).
class CategorySpendCard extends StatelessWidget {
  const CategorySpendCard({super.key, required this.categories});

  final List<CategorySpend> categories;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);

    return AnalyticsCard(
      title: 'Monthly spend by category',
      subtitle: 'Normalized monthly cost across active plans',
      child: categories.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'No active category spend yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.mutedInk,
                ),
              ),
            )
          : Column(
              children: [
                for (var i = 0; i < categories.length; i++) ...[
                  if (i > 0) const SizedBox(height: 16),
                  _CategoryRow(
                    item: categories[i],
                    barColor: palette.ink.withValues(
                      alpha: (0.82 - i * 0.11).clamp(0.28, 0.82),
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.item, required this.barColor});

  final CategorySpend item;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);
    final pct = (item.fraction * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.category.label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Text(
              '${formatCents(item.monthlyCents)}/mo',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w600,
                fontFeatures: tabularFigures,
              ),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 34,
              child: Text(
                '$pct%',
                textAlign: TextAlign.right,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.mutedInk,
                  fontFeatures: tabularFigures,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 6,
            width: double.infinity,
            child: ColoredBox(
              color: palette.barTrack,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: item.fraction),
                duration: const Duration(milliseconds: 550),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) => FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  child: child,
                ),
                child: ColoredBox(color: barColor),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
