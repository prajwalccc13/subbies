import 'package:subbies/models/subscription.dart';
import 'package:subbies/services/spending_forecast.dart';

/// Normalized monthly spend for a single subscription, in whole cents.
int normalizedMonthlyCents(Subscription subscription) => switch (subscription.cycle) {
      BillingCycle.weekly => (subscription.priceCents * 52 / 12).round(),
      BillingCycle.monthly => subscription.priceCents,
      BillingCycle.yearly => (subscription.priceCents / 12).round(),
    };

/// Normalized yearly spend for a single subscription, in whole cents.
int normalizedYearlyCents(Subscription subscription) => switch (subscription.cycle) {
      BillingCycle.weekly => subscription.priceCents * 52,
      BillingCycle.monthly => subscription.priceCents * 12,
      BillingCycle.yearly => subscription.priceCents,
    };

class CategorySpend {
  const CategorySpend({
    required this.category,
    required this.monthlyCents,
    required this.fraction,
    required this.count,
  });

  final SubscriptionCategory category;
  final int monthlyCents;
  final double fraction;
  final int count;
}

class MonthlyCashFlowPoint {
  const MonthlyCashFlowPoint({
    required this.year,
    required this.month,
    required this.totalCents,
    required this.chargeCount,
  });

  final int year;
  final int month;
  final int totalCents;
  final int chargeCount;

  DateTime get monthStart => DateTime(year, month, 1);
}

class CycleSpend {
  const CycleSpend({
    required this.cycle,
    required this.yearlyCents,
    required this.count,
    required this.fraction,
  });

  final BillingCycle cycle;
  final int yearlyCents;
  final int count;
  final double fraction;
}

class SpenderItem {
  const SpenderItem({
    required this.subscription,
    required this.monthlyCents,
    required this.share,
  });

  final Subscription subscription;
  final int monthlyCents;
  final double share;
}

/// Pure-Dart analytics snapshot computed entirely in integer cents.
class AnalyticsSummary {
  const AnalyticsSummary({
    required this.totalCount,
    required this.activeCount,
    required this.pausedCount,
    required this.activeTrialCount,
    required this.monthlySpendCents,
    required this.yearlySpendCents,
    required this.averageMonthlyCents,
    required this.mostExpensive,
    required this.pausedMonthlySavingsCents,
    required this.pausedYearlySavingsCents,
    required this.upcoming30DaysCents,
    required this.upcoming30DaysChargeCount,
    required this.trialExposureMonthlyCents,
    required this.categoryBreakdown,
    required this.monthlyCashFlow,
    required this.billingCycleBreakdown,
    required this.topSpenders,
    required this.topSpendersShare,
  });

  final int totalCount;
  final int activeCount;
  final int pausedCount;
  final int activeTrialCount;

  final int monthlySpendCents;
  final int yearlySpendCents;
  final int averageMonthlyCents;
  final SpenderItem? mostExpensive;

  final int pausedMonthlySavingsCents;
  final int pausedYearlySavingsCents;

  final int upcoming30DaysCents;
  final int upcoming30DaysChargeCount;
  final int trialExposureMonthlyCents;

  final List<CategorySpend> categoryBreakdown;
  final List<MonthlyCashFlowPoint> monthlyCashFlow;
  final List<CycleSpend> billingCycleBreakdown;
  final List<SpenderItem> topSpenders;
  final double topSpendersShare;

  bool get isEmpty => totalCount == 0;
  bool get hasActiveSpend => activeCount > 0;
  bool get allPaused => totalCount > 0 && pausedCount == totalCount;
  bool get onlyTrials =>
      totalCount > 0 && activeCount == 0 && activeTrialCount > 0;

  /// Computes a complete [AnalyticsSummary] for [subscriptions] as of [today].
  ///
  /// - Active spend excludes paused subscriptions and running free trials.
  /// - Upcoming 30-day spend sums exact charges in `[today, today + 30 days]`
  ///   for all non-paused subscriptions (including trials that convert in that
  ///   window if not canceled).
  /// - 12-month cash flow aggregates exact projected charges per calendar month
  ///   starting from [today]'s month.
  factory AnalyticsSummary.compute(
    List<Subscription> subscriptions,
    DateTime today,
  ) {
    final todayDate = DateTime(today.year, today.month, today.day);

    final charging = <Subscription>[];
    final paused = <Subscription>[];
    final trials = <Subscription>[];

    for (final s in subscriptions) {
      if (s.isPaused) {
        paused.add(s);
      } else if (s.isOnTrial(todayDate)) {
        trials.add(s);
      } else {
        charging.add(s);
      }
    }

    // Active monthly & yearly totals (integer cents).
    var monthlySpendCents = 0;
    var yearlySpendCents = 0;
    for (final s in charging) {
      monthlySpendCents += normalizedMonthlyCents(s);
      yearlySpendCents += normalizedYearlyCents(s);
    }

    final averageMonthlyCents =
        charging.isEmpty ? 0 : (monthlySpendCents / charging.length).round();

    // Paused savings.
    var pausedMonthlySavingsCents = 0;
    var pausedYearlySavingsCents = 0;
    for (final s in paused) {
      pausedMonthlySavingsCents += normalizedMonthlyCents(s);
      pausedYearlySavingsCents += normalizedYearlyCents(s);
    }

    // Trial exposure (potential monthly cost if not canceled).
    var trialExposureMonthlyCents = 0;
    for (final s in trials) {
      trialExposureMonthlyCents += normalizedMonthlyCents(s);
    }

    // Upcoming 30-day exact cash outflow.
    final windowEnd = DateTime(todayDate.year, todayDate.month, todayDate.day + 30);
    var upcoming30DaysCents = 0;
    var upcoming30DaysChargeCount = 0;
    for (final s in subscriptions) {
      if (s.isPaused) continue;
      final dates = s.chargeDatesBetween(todayDate, windowEnd);
      upcoming30DaysChargeCount += dates.length;
      upcoming30DaysCents += dates.length * s.priceCents;
    }

    // Category breakdown (active charging subscriptions).
    final catTotals = <SubscriptionCategory, int>{};
    final catCounts = <SubscriptionCategory, int>{};
    for (final s in charging) {
      catTotals[s.category] =
          (catTotals[s.category] ?? 0) + normalizedMonthlyCents(s);
      catCounts[s.category] = (catCounts[s.category] ?? 0) + 1;
    }
    final categoryBreakdown = catTotals.entries
        .map(
          (e) => CategorySpend(
            category: e.key,
            monthlyCents: e.value,
            fraction: monthlySpendCents == 0 ? 0 : e.value / monthlySpendCents,
            count: catCounts[e.key] ?? 0,
          ),
        )
        .toList()
      ..sort((a, b) => b.monthlyCents.compareTo(a.monthlyCents));

    // 12-month cash flow forecast (exact scheduled charges per calendar month).
    final monthlyCashFlow = <MonthlyCashFlowPoint>[];
    for (var i = 0; i < 12; i++) {
      final monthStart = DateTime(todayDate.year, todayDate.month + i, 1);
      final monthEnd = lastDayOfMonth(monthStart);
      var totalCents = 0;
      var chargeCount = 0;
      for (final s in subscriptions) {
        if (s.isPaused) continue;
        final dates = s.chargeDatesBetween(monthStart, monthEnd);
        chargeCount += dates.length;
        totalCents += dates.length * s.priceCents;
      }
      monthlyCashFlow.add(
        MonthlyCashFlowPoint(
          year: monthStart.year,
          month: monthStart.month,
          totalCents: totalCents,
          chargeCount: chargeCount,
        ),
      );
    }

    // Billing cycle breakdown (annualized spend across charging subscriptions).
    final cycleTotals = {
      for (final c in BillingCycle.values) c: 0,
    };
    final cycleCounts = {
      for (final c in BillingCycle.values) c: 0,
    };
    for (final s in charging) {
      cycleTotals[s.cycle] =
          (cycleTotals[s.cycle] ?? 0) + normalizedYearlyCents(s);
      cycleCounts[s.cycle] = (cycleCounts[s.cycle] ?? 0) + 1;
    }
    final billingCycleBreakdown = [
      for (final cycle in BillingCycle.values)
        CycleSpend(
          cycle: cycle,
          yearlyCents: cycleTotals[cycle]!,
          count: cycleCounts[cycle]!,
          fraction: yearlySpendCents == 0
              ? 0
              : cycleTotals[cycle]! / yearlySpendCents,
        ),
    ];

    // Top spenders & concentration (top 3 charging subscriptions).
    final ranked = charging
        .map(
          (s) {
            final monthly = normalizedMonthlyCents(s);
            return SpenderItem(
              subscription: s,
              monthlyCents: monthly,
              share: monthlySpendCents == 0 ? 0 : monthly / monthlySpendCents,
            );
          },
        )
        .toList()
      ..sort((a, b) {
        final cmp = b.monthlyCents.compareTo(a.monthlyCents);
        return cmp != 0 ? cmp : a.subscription.name.compareTo(b.subscription.name);
      });

    final topSpenders = ranked.take(3).toList();
    final topSpendersCents =
        topSpenders.fold<int>(0, (sum, item) => sum + item.monthlyCents);
    final topSpendersShare =
        monthlySpendCents == 0 ? 0.0 : topSpendersCents / monthlySpendCents;

    return AnalyticsSummary(
      totalCount: subscriptions.length,
      activeCount: charging.length,
      pausedCount: paused.length,
      activeTrialCount: trials.length,
      monthlySpendCents: monthlySpendCents,
      yearlySpendCents: yearlySpendCents,
      averageMonthlyCents: averageMonthlyCents,
      mostExpensive: ranked.isEmpty ? null : ranked.first,
      pausedMonthlySavingsCents: pausedMonthlySavingsCents,
      pausedYearlySavingsCents: pausedYearlySavingsCents,
      upcoming30DaysCents: upcoming30DaysCents,
      upcoming30DaysChargeCount: upcoming30DaysChargeCount,
      trialExposureMonthlyCents: trialExposureMonthlyCents,
      categoryBreakdown: categoryBreakdown,
      monthlyCashFlow: monthlyCashFlow,
      billingCycleBreakdown: billingCycleBreakdown,
      topSpenders: topSpenders,
      topSpendersShare: topSpendersShare,
    );
  }
}
