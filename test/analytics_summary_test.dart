import 'package:flutter_test/flutter_test.dart';

import 'package:subbies/models/analytics_summary.dart';
import 'package:subbies/models/subscription.dart';

Subscription _sub({
  required String id,
  required String name,
  required int priceCents,
  BillingCycle cycle = BillingCycle.monthly,
  SubscriptionCategory category = SubscriptionCategory.entertainment,
  required DateTime startDate,
  bool isFreeTrial = false,
  bool isPaused = false,
}) =>
    Subscription(
      id: id,
      name: name,
      priceCents: priceCents,
      cycle: cycle,
      category: category,
      startDate: startDate,
      isFreeTrial: isFreeTrial,
      isPaused: isPaused,
    );

void main() {
  final today = DateTime(2026, 6, 10);

  group('empty and edge states', () {
    test('empty list produces zeroed summary', () {
      final summary = AnalyticsSummary.compute(const [], today);

      expect(summary.isEmpty, isTrue);
      expect(summary.hasActiveSpend, isFalse);
      expect(summary.allPaused, isFalse);
      expect(summary.onlyTrials, isFalse);
      expect(summary.monthlySpendCents, 0);
      expect(summary.yearlySpendCents, 0);
      expect(summary.averageMonthlyCents, 0);
      expect(summary.mostExpensive, isNull);
      expect(summary.upcoming30DaysCents, 0);
      expect(summary.trialExposureMonthlyCents, 0);
      expect(summary.categoryBreakdown, isEmpty);
      expect(summary.monthlyCashFlow, hasLength(12));
      expect(summary.monthlyCashFlow.every((m) => m.totalCents == 0), isTrue);
      expect(summary.topSpenders, isEmpty);
    });

    test('all paused reports paused savings and zero active spend', () {
      final summary = AnalyticsSummary.compute([
        _sub(
          id: 'p1',
          name: 'Gym',
          priceCents: 5000,
          category: SubscriptionCategory.health,
          startDate: DateTime(2026, 1, 1),
          isPaused: true,
        ),
        _sub(
          id: 'p2',
          name: 'Annual Cloud',
          priceCents: 12000,
          cycle: BillingCycle.yearly,
          category: SubscriptionCategory.utilities,
          startDate: DateTime(2026, 2, 1),
          isPaused: true,
        ),
      ], today);

      expect(summary.allPaused, isTrue);
      expect(summary.hasActiveSpend, isFalse);
      expect(summary.pausedCount, 2);
      expect(summary.pausedMonthlySavingsCents, 6000);
      expect(summary.pausedYearlySavingsCents, 72000);
      expect(summary.upcoming30DaysCents, 0);
      expect(summary.monthlyCashFlow.every((m) => m.totalCents == 0), isTrue);
    });

    test('only active trials reports trial exposure and upcoming conversion charge', () {
      final summary = AnalyticsSummary.compute([
        _sub(
          id: 't1',
          name: 'Disney+',
          priceCents: 1399,
          startDate: DateTime(2026, 6, 15), // Ends in 5 days
          isFreeTrial: true,
        ),
        _sub(
          id: 't2',
          name: 'Annual Trial',
          priceCents: 12000,
          cycle: BillingCycle.yearly,
          startDate: DateTime(2026, 8, 1), // Outside 30-day window
          isFreeTrial: true,
        ),
      ], today);

      expect(summary.onlyTrials, isTrue);
      expect(summary.activeCount, 0);
      expect(summary.activeTrialCount, 2);
      expect(summary.monthlySpendCents, 0);
      expect(summary.trialExposureMonthlyCents, 1399 + 1000);
      // Only Disney+ converts within 30 days.
      expect(summary.upcoming30DaysCents, 1399);
      expect(summary.upcoming30DaysChargeCount, 1);
    });
  });

  group('mixed billing cycles, paused items, and trials', () {
    final subs = [
      // Monthly: $20/mo ($240/yr), charges on 15th
      _sub(
        id: 'm1',
        name: 'ChatGPT Plus',
        priceCents: 2000,
        cycle: BillingCycle.monthly,
        category: SubscriptionCategory.productivity,
        startDate: DateTime(2026, 1, 15),
      ),
      // Yearly: $120/yr ($10/mo), charges on Oct 1
      _sub(
        id: 'y1',
        name: 'Amazon Prime',
        priceCents: 12000,
        cycle: BillingCycle.yearly,
        category: SubscriptionCategory.other,
        startDate: DateTime(2025, 10, 1),
      ),
      // Weekly: $5/wk ($260/yr, ~$21.67/mo -> 2167 cents), charges every Wednesday (June 10 is Wed)
      _sub(
        id: 'w1',
        name: 'Coffee Club',
        priceCents: 500,
        cycle: BillingCycle.weekly,
        category: SubscriptionCategory.other,
        startDate: DateTime(2026, 6, 3),
      ),
      // Monthly: $12/mo ($144/yr), charges on 20th
      _sub(
        id: 'm2',
        name: 'Spotify',
        priceCents: 1200,
        cycle: BillingCycle.monthly,
        category: SubscriptionCategory.music,
        startDate: DateTime(2026, 1, 20),
      ),
      // Paused: $15/mo -> excluded from spend & forecast
      _sub(
        id: 'p1',
        name: 'Netflix',
        priceCents: 1500,
        cycle: BillingCycle.monthly,
        category: SubscriptionCategory.entertainment,
        startDate: DateTime(2026, 1, 12),
        isPaused: true,
      ),
      // Trial: $10/mo, ends June 25 -> excluded from active spend, included in trial exposure & 30-day upcoming
      _sub(
        id: 't1',
        name: 'Notion',
        priceCents: 1000,
        cycle: BillingCycle.monthly,
        category: SubscriptionCategory.productivity,
        startDate: DateTime(2026, 6, 25),
        isFreeTrial: true,
      ),
    ];

    test('computes KPI totals accurately in integer cents', () {
      final summary = AnalyticsSummary.compute(subs, today);

      expect(summary.totalCount, 6);
      expect(summary.activeCount, 4);
      expect(summary.pausedCount, 1);
      expect(summary.activeTrialCount, 1);

      // Monthly: 2000 + 1000 + 2167 + 1200 = 6367
      expect(summary.monthlySpendCents, 6367);
      // Yearly: 24000 + 12000 + 26000 + 14400 = 76400
      expect(summary.yearlySpendCents, 76400);
      // Average: round(6367 / 4) = 1592
      expect(summary.averageMonthlyCents, 1592);
      // Most expensive: Coffee Club (2167/mo)
      expect(summary.mostExpensive?.subscription.id, 'w1');
      expect(summary.mostExpensive?.monthlyCents, 2167);
      // Paused savings
      expect(summary.pausedMonthlySavingsCents, 1500);
      expect(summary.pausedYearlySavingsCents, 18000);
      // Trial exposure
      expect(summary.trialExposureMonthlyCents, 1000);
    });

    test('computes exact upcoming 30-day spend', () {
      final summary = AnalyticsSummary.compute(subs, today);
      // Window: June 10 .. July 10 inclusive
      // m1 (15th): June 15 = 2000
      // y1 (Oct 1): 0
      // w1 (Wednesdays: June 10, June 17, June 24, July 1, July 8) = 5 * 500 = 2500
      // m2 (20th): June 20 = 1200
      // p1 (paused): 0
      // t1 (trial ends June 25): June 25 = 1000
      expect(summary.upcoming30DaysCents, 2000 + 2500 + 1200 + 1000);
      expect(summary.upcoming30DaysChargeCount, 1 + 5 + 1 + 1);
    });

    test('12-month cash flow shows October annual renewal spike', () {
      final summary = AnalyticsSummary.compute(subs, today);
      expect(summary.monthlyCashFlow, hasLength(12));
      expect(summary.monthlyCashFlow.first.year, 2026);
      expect(summary.monthlyCashFlow.first.month, 6);

      // Index 4 is October 2026 (includes Amazon Prime $120 annual spike).
      final oct = summary.monthlyCashFlow[4];
      expect(oct.year, 2026);
      expect(oct.month, 10);
      // Oct charges: m1 (2000) + y1 (12000) + w1 (4 Wednesdays in Oct 2026: 7, 14, 21, 28 -> 2000) + m2 (1200) + t1 (1000)
      expect(oct.totalCents, 2000 + 12000 + 2000 + 1200 + 1000);
    });

    test('billing cycle breakdown sums annualized spend cleanly', () {
      final summary = AnalyticsSummary.compute(subs, today);
      final byCycle = {
        for (final c in summary.billingCycleBreakdown) c.cycle: c,
      };
      expect(byCycle[BillingCycle.weekly]!.yearlyCents, 26000);
      expect(byCycle[BillingCycle.weekly]!.count, 1);
      expect(byCycle[BillingCycle.monthly]!.yearlyCents, 24000 + 14400);
      expect(byCycle[BillingCycle.monthly]!.count, 2);
      expect(byCycle[BillingCycle.yearly]!.yearlyCents, 12000);
      expect(byCycle[BillingCycle.yearly]!.count, 1);

      final sumFractions = summary.billingCycleBreakdown
          .fold<double>(0, (sum, c) => sum + c.fraction);
      expect(sumFractions, closeTo(1.0, 0.0001));
    });

    test('top spenders returns top 3 and concentration share', () {
      final summary = AnalyticsSummary.compute(subs, today);
      expect(summary.topSpenders, hasLength(3));
      expect(
        summary.topSpenders.map((s) => s.subscription.id),
        ['w1', 'm1', 'm2'],
      );
      // Top 3 = 2167 + 2000 + 1200 = 5367 out of 6367
      expect(summary.topSpendersShare, closeTo(5367 / 6367, 0.0001));
    });
  });
}
