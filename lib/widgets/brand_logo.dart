import 'package:flutter/material.dart';

/// Displays the Subbies brand mark from `assets/logo.png` inside a rounded
/// container, with an optional wordmark alongside it.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.size = 40,
    this.showWordmark = false,
    this.wordmarkStyle,
  });

  final double size;
  final bool showWordmark;
  final TextStyle? wordmarkStyle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(size * 0.26);

    final mark = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.7),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: 'Subbies logo',
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: const Color(0xFFF8D8BC),
          child: Icon(
            Icons.autorenew_rounded,
            color: const Color(0xFF3B2820),
            size: size * 0.6,
          ),
        ),
      ),
    );

    if (!showWordmark) return mark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.3),
        Text(
          'Subbies',
          style: wordmarkStyle ??
              theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
        ),
      ],
    );
  }
}
