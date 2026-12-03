import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:subbies/state/subscriptions_controller.dart';
import 'package:subbies/theme/app_theme.dart';
import 'package:subbies/widgets/brand_logo.dart';

/// Displays the branded Subbies launch screen briefly above the active router
/// view without interfering with `go_router` deep links, then fades out smoothly
/// once initial state is ready.
class BrandedSplashOverlay extends StatefulWidget {
  const BrandedSplashOverlay({
    super.key,
    required this.child,
    this.minDisplayDuration = const Duration(milliseconds: 450),
    this.maxWaitDuration = const Duration(milliseconds: 900),
    this.fadeDuration = const Duration(milliseconds: 350),
  });

  final Widget child;
  final Duration minDisplayDuration;
  final Duration maxWaitDuration;
  final Duration fadeDuration;

  @override
  State<BrandedSplashOverlay> createState() => _BrandedSplashOverlayState();
}

class _BrandedSplashOverlayState extends State<BrandedSplashOverlay> {
  bool _minTimeElapsed = false;
  bool _fadingOut = false;
  bool _dismissed = false;

  Timer? _minTimer;
  Timer? _maxTimer;
  Timer? _fadeTimer;

  @override
  void initState() {
    super.initState();
    _minTimer = Timer(widget.minDisplayDuration, () {
      if (!mounted) return;
      _minTimeElapsed = true;
      _maybeFadeOut();
    });
    _maxTimer = Timer(widget.maxWaitDuration, () {
      if (!mounted) return;
      _startFadeOut();
    });
  }

  void _maybeFadeOut() {
    if (_fadingOut || _dismissed || !_minTimeElapsed) return;
    final controller = context.read<SubscriptionsController?>();
    if (controller == null || !controller.isLoading) {
      _startFadeOut();
    }
  }

  void _startFadeOut() {
    if (_fadingOut || _dismissed) return;
    setState(() => _fadingOut = true);
    _fadeTimer = Timer(widget.fadeDuration, () {
      if (!mounted) return;
      setState(() => _dismissed = true);
    });
  }

  @override
  void dispose() {
    _minTimer?.cancel();
    _maxTimer?.cancel();
    _fadeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_dismissed) {
      final isLoading = context.select<SubscriptionsController?, bool>(
        (c) => c?.isLoading ?? false,
      );
      if (!isLoading && _minTimeElapsed && !_fadingOut) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _startFadeOut();
        });
      }
    }

    return Stack(
      children: [
        widget.child,
        if (!_dismissed)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: _fadingOut,
              child: AnimatedOpacity(
                opacity: _fadingOut ? 0.0 : 1.0,
                duration: widget.fadeDuration,
                curve: Curves.easeOut,
                child: const _BrandedSplashSurface(),
              ),
            ),
          ),
      ],
    );
  }
}

class _BrandedSplashSurface extends StatelessWidget {
  const _BrandedSplashSurface();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final background =
        isDark ? AppBrandColors.deepEspresso : AppBrandColors.warmCream;
    final ink = isDark ? AppBrandColors.warmCream : AppBrandColors.espresso;

    return ColoredBox(
      color: background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo(size: 96),
            const SizedBox(height: 20),
            Text(
              'Subbies',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.5,
                color: ink,
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'a subscription tracker',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                letterSpacing: 0.3,
                color: ink.withValues(alpha: 0.65),
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
