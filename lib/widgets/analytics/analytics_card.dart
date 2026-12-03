import 'package:flutter/material.dart';

/// Restrained 90/8/2 editorial color tokens for the Analytics dashboard.
class AnalyticsPalette {
  const AnalyticsPalette({
    required this.cardSurface,
    required this.ink,
    required this.mutedInk,
    required this.hairline,
    required this.gridLine,
    required this.barTrack,
    required this.barMuted,
    required this.accent,
    required this.cycleTones,
  });

  factory AnalyticsPalette.of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      const ink = Color(0xFFF5ECE4);
      const cream = Color(0xFFFDF6EE);
      return AnalyticsPalette(
        cardSurface: const Color(0xFF241A16),
        ink: ink,
        mutedInk: ink.withValues(alpha: 0.60),
        hairline: cream.withValues(alpha: 0.09),
        gridLine: cream.withValues(alpha: 0.06),
        barTrack: cream.withValues(alpha: 0.08),
        barMuted: ink.withValues(alpha: 0.38),
        accent: const Color(0xFFF27D65),
        cycleTones: const [
          Color(0xFFF5ECE4),
          Color(0xFFA89486),
          Color(0xFF5E4B42),
        ],
      );
    }
    const ink = Color(0xFF3B2820);
    return AnalyticsPalette(
      cardSurface: const Color(0xFFFFFBF6),
      ink: ink,
      mutedInk: ink.withValues(alpha: 0.60),
      hairline: ink.withValues(alpha: 0.09),
      gridLine: ink.withValues(alpha: 0.06),
      barTrack: ink.withValues(alpha: 0.08),
      barMuted: ink.withValues(alpha: 0.38),
      accent: const Color(0xFFF27D65),
      cycleTones: const [
        Color(0xFF3B2820),
        Color(0xFF7D6458),
        Color(0xFFC9B5A4),
      ],
    );
  }

  final Color cardSurface;
  final Color ink;
  final Color mutedInk;
  final Color hairline;
  final Color gridLine;
  final Color barTrack;
  final Color barMuted;
  final Color accent;
  final List<Color> cycleTones;
}

/// Flat editorial card with a 1px hairline border and 12px corner radius.
class AnalyticsCard extends StatelessWidget {
  const AnalyticsCard({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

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
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.1,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: palette.mutedInk,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}
