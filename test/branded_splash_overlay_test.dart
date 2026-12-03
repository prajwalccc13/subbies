import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:subbies/data/in_memory_subscription_repository.dart';
import 'package:subbies/state/subscriptions_controller.dart';
import 'package:subbies/theme/app_theme.dart';
import 'package:subbies/widgets/branded_splash_overlay.dart';

void main() {
  testWidgets('renders branded splash then fades out once loaded', (
    tester,
  ) async {
    final controller = SubscriptionsController(InMemorySubscriptionRepository());
    await controller.load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: MaterialApp(
          theme: AppTheme.light,
          home: const BrandedSplashOverlay(
            minDisplayDuration: Duration(milliseconds: 200),
            maxWaitDuration: Duration(milliseconds: 500),
            fadeDuration: Duration(milliseconds: 150),
            child: Scaffold(body: Text('Main content')),
          ),
        ),
      ),
    );

    // Initially visible with exact brand title and lowercase subtitle.
    expect(find.text('Subbies'), findsOneWidget);
    expect(find.text('a subscription tracker'), findsOneWidget);
    expect(find.text('Main content'), findsOneWidget);

    // After minDisplayDuration + fadeDuration, splash overlay is removed.
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('a subscription tracker'), findsNothing);
    expect(find.text('Main content'), findsOneWidget);
  });
}
