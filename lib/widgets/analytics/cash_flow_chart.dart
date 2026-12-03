import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:subbies/models/analytics_summary.dart';
import 'package:subbies/theme/app_theme.dart';
import 'package:subbies/utils/money.dart';
import 'package:subbies/widgets/analytics/analytics_card.dart';

/// Minimalist 12-month cash flow bar chart: muted Espresso bars with 4px top
/// radius, 2 faint dashed reference lines, 3-letter month labels, and Soft
/// Coral reserved strictly for the peak spike or currently selected month.
class CashFlowForecastCard extends StatefulWidget {
  const CashFlowForecastCard({super.key, required this.points});

  final List<MonthlyCashFlowPoint> points;

  @override
  State<CashFlowForecastCard> createState() => _CashFlowForecastCardState();
}

class _CashFlowForecastCardState extends State<CashFlowForecastCard> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);

    if (widget.points.isEmpty) {
      return const SizedBox.shrink();
    }

    var maxCents = 0;
    var peakIndex = 0;
    for (var i = 0; i < widget.points.length; i++) {
      if (widget.points[i].totalCents > maxCents) {
        maxCents = widget.points[i].totalCents;
        peakIndex = i;
      }
    }

    final activeIndex = _selectedIndex ?? peakIndex;
    final activePoint = widget.points[activeIndex];

    return AnalyticsCard(
      title: '12-month cash flow',
      subtitle: maxCents == 0
          ? 'Projected charges by month'
          : '${DateFormat('MMMM y').format(activePoint.monthStart)} · '
              '${activePoint.chargeCount} '
              '${activePoint.chargeCount == 1 ? 'charge' : 'charges'}'
              '${activeIndex == peakIndex ? ' · peak' : ''}',
      trailing: maxCents > 0
          ? Text(
              formatCents(activePoint.totalCents),
              style: theme.textTheme.titleSmall?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w700,
                fontFeatures: tabularFigures,
              ),
            )
          : null,
      child: maxCents == 0
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No scheduled charges over the next 12 months.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.mutedInk,
                ),
              ),
            )
          : SizedBox(
              height: 164,
              child: Stack(
                children: [
                  Positioned.fill(
                    bottom: 24,
                    child: CustomPaint(
                      painter: _DashedGuidePainter(color: palette.gridLine),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (var i = 0; i < widget.points.length; i++)
                        Expanded(
                          child: _MonthBar(
                            point: widget.points[i],
                            ratio: widget.points[i].totalCents / maxCents,
                            isHighlighted: i == activeIndex,
                            onTap: () => setState(() => _selectedIndex = i),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  const _MonthBar({
    required this.point,
    required this.ratio,
    required this.isHighlighted,
    required this.onTap,
  });

  final MonthlyCashFlowPoint point;
  final double ratio;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);
    final monthShort = DateFormat('MMM').format(point.monthStart);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(
                    begin: 0,
                    end: math.max(ratio, point.totalCents > 0 ? 0.05 : 0),
                  ),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) => FractionallySizedBox(
                    heightFactor: value,
                    widthFactor: 0.62,
                    child: child,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: isHighlighted ? palette.accent : palette.barMuted,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 16,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  monthShort,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight:
                        isHighlighted ? FontWeight.w700 : FontWeight.w500,
                    color: isHighlighted ? palette.ink : palette.mutedInk,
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

class _DashedGuidePainter extends CustomPainter {
  const _DashedGuidePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;

    // Two subtle horizontal dashed reference lines (mid and top).
    for (final y in [size.height * 0.25, size.height * 0.62]) {
      const dashWidth = 4.0;
      const dashGap = 4.0;
      var x = 0.0;
      while (x < size.width) {
        canvas.drawLine(
          Offset(x, y),
          Offset(math.min(x + dashWidth, size.width), y),
          paint,
        );
        x += dashWidth + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedGuidePainter oldDelegate) =>
      oldDelegate.color != color;
}
