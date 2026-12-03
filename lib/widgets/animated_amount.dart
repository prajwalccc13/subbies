import 'package:flutter/material.dart';

import 'package:subbies/utils/money.dart';


class AnimatedAmount extends StatelessWidget {
  const AnimatedAmount({
    super.key,
    required this.cents,
    this.style,
  });

  final double cents;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: cents),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeInOutCubic,
      builder: (context, value, child) => Text(
        formatCents(value),
        style: style,
      ),
    );
  }
}