import 'dart:math';


enum BillingCycle {
  weekly('Weekly', 'wk'),
  monthly('Monthly', 'mo'),
  yearly('Yearly', 'yr');

  const BillingCycle(this.label, this.shortLabel);
  final String label;
  final String shortLabel;
}


enum SubscriptionCategory {
  entertainment('Entertainment'),
  music('Music'),
  productivity('Productivity'),
  utilities('Utilities'),
  health('Health'),
  other('Other');

  const SubscriptionCategory(this.label);
  final String label; 
}

class Subscription {
  const Subscription({
    required this.id,
    required this.name,
    required this.priceCents,
    required this.cycle,
    required this.category,
    required this.startDate,
    this.isFreeTrial = false,
    this.isPaused = false,
    this.brandColor,
  });

  final String id;
  final String name;

  final int priceCents;
  final BillingCycle cycle;
  final SubscriptionCategory category;
  final DateTime startDate;
  final bool isFreeTrial;
  final bool isPaused;
  final int? brandColor;


  double get monthlyCents => switch(cycle) {
    BillingCycle.weekly => priceCents * 52 / 12,
    BillingCycle.monthly => priceCents.toDouble(),
    BillingCycle.yearly => priceCents / 12,
  };

  double get yearlyCents => monthlyCents * 12;

  bool isOnTrial(DateTime today) {
    if(!isFreeTrial) return false;
    final todayDate = DateTime(today.year, today.month, today.day);
    final trialEnd = DateTime(startDate.year, startDate.month, startDate.day);
    
    return !todayDate.isAfter(trialEnd);
  }

   /// Should this subscription count in "what am I paying"?
  /// Not if it's paused, and not while the free trial is running.
  bool countsTowardSpend(DateTime today) => !isPaused && !isOnTrial(today);

  DateTime nextRenewal(DateTime today) {
    final todayDate = DateTime(today.year, today.month, today.day);

    var cycles = 0;
    var date = _chargeDate(cycles);

    while (date.isBefore(todayDate)) {
      cycles++;
      date = _chargeDate(cycles);
    }
    return date;
  }

  int daysUntilRenewal(DateTime today) {
    final next = nextRenewal(today);
    final from = DateTime.utc(today.year, today.month, today.day);
    final to = DateTime.utc(next.year, next.month, next.day);
    return to.difference(from).inDays;
  } 

  // The date of charge number `n`.
  DateTime _chargeDate(int n) => switch(cycle) {
    BillingCycle.weekly => 
      DateTime(startDate.year, startDate.month, startDate.day + 7 *n),
    BillingCycle.monthly => _addMonths(startDate, n),
    BillingCycle.yearly => _addMonths(startDate, 12 * n),
  };

  static DateTime _addMonths(DateTime date, int months) {
    final firstOfMonth = DateTime(date.year, date.month + months, 1);

    final daysInMonth = 
      DateTime(firstOfMonth.year, firstOfMonth.month + 1, 0).day;
    return DateTime(
      firstOfMonth.year,
      firstOfMonth.month,
      min(date.day, daysInMonth),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'priceCents': priceCents,
    'cycle': cycle.name,
    'category': category.name,
    'startDate': startDate.toIso8601String(),
    'isFreeTrial': isFreeTrial, 
    'isPaused': isPaused,
    'brandColor': brandColor,
  };

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
    id: json['id'] as String,
    name: json['name'] as String,
    priceCents: (json['priceCents'] as num).toInt(),
    cycle: BillingCycle.values.byName(json['cycle'] as String),
    category: SubscriptionCategory.values.byName(json['category'] as String),
    startDate: DateTime.parse(json['startDate'] as String),
    isFreeTrial: json['isFreeTrial'] as bool? ?? false,
    isPaused: json['isPaused'] as bool? ?? false,
    brandColor: (json['brandColor'] as num?)?.toInt(),
  );

  /// every charge date from [from] to [to] (both days included),
  /// oldest first. Paused subscriptions have none.
  List<DateTime> chargeDatesBetween(DateTime from, DateTime to) {
    if (isPaused) return const [];

    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day);
    if (start.isAfter(end)) return const [];
    final dates = <DateTime>[];

    // `for (var n = 0; ; n++)` has no stop condition of its own: it runs
    // until we `break` out of it, once we've gone past the end date.
    for (var n = 0; ; n++) {
      final date = _chargeDate(n);
      if (date.isAfter(end)) break;
      if (!date.isBefore(start)) dates.add(date);
    }
    return dates;

  }

}


