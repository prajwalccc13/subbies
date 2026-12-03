import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:subbies/layout/app_layout.dart';
import 'package:subbies/models/analytics_summary.dart';
import 'package:subbies/services/account_sync.dart';
import 'package:subbies/state/subscriptions_controller.dart';
import 'package:subbies/widgets/analytics/analytics_card.dart';
import 'package:subbies/widgets/analytics/billing_cycle_chart.dart';
import 'package:subbies/widgets/analytics/cash_flow_chart.dart';
import 'package:subbies/widgets/analytics/category_spend_chart.dart';
import 'package:subbies/widgets/analytics/kpi_grid.dart';
import 'package:subbies/widgets/analytics/top_spenders_card.dart';
import 'package:subbies/widgets/brand_logo.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SubscriptionsController>();
    final palette = AnalyticsPalette.of(context);

    final Widget body;
    if (controller.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final summary = AnalyticsSummary.compute(
        controller.subscriptions,
        DateTime.now(),
      );

      if (summary.isEmpty) {
        body = _EmptyAnalytics(
          onExploreDemo: () => context.read<AccountSync>().enterDemo(),
        );
      } else {
        body = LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isDesktop = width >= 960;
            final isTablet = width >= 640;
            final kpiColumns = isTablet ? 3 : 2;
            final gutter = centeredGutter(
              width,
              maxWidth: isDesktop ? 1120 : 840,
            );

            return ListView(
              padding: EdgeInsets.fromLTRB(gutter, 16, gutter, 40),
              children: [
                if (summary.allPaused)
                  _StatusNote(
                    message:
                        'All ${summary.pausedCount} subscriptions are paused. '
                        'Unpause one to see active spend breakdowns.',
                  )
                else if (summary.onlyTrials)
                  const _StatusNote(
                    message:
                        'Only active free trials are tracked right now. '
                        'Projected cash flow assumes trials convert.',
                  ),

                AnalyticsKpiGrid(summary: summary, columns: kpiColumns),
                const SizedBox(height: 24),

                if (isDesktop) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: CashFlowForecastCard(
                          points: summary.monthlyCashFlow,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 2,
                        child: BillingCycleBreakdownCard(
                          cycles: summary.billingCycleBreakdown,
                          yearlyTotalCents: summary.yearlySpendCents,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: CategorySpendCard(
                          categories: summary.categoryBreakdown,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: TopSpendersCard(
                          topSpenders: summary.topSpenders,
                          combinedShare: summary.topSpendersShare,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  CashFlowForecastCard(points: summary.monthlyCashFlow),
                  const SizedBox(height: 24),
                  CategorySpendCard(categories: summary.categoryBreakdown),
                  const SizedBox(height: 24),
                  BillingCycleBreakdownCard(
                    cycles: summary.billingCycleBreakdown,
                    yearlyTotalCents: summary.yearlySpendCents,
                  ),
                  const SizedBox(height: 24),
                  TopSpendersCard(
                    topSpenders: summary.topSpenders,
                    combinedShare: summary.topSpendersShare,
                  ),
                ],
              ],
            );
          },
        );
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: palette.hairline),
        ),
      ),
      body: body,
    );
  }
}

class _StatusNote extends StatelessWidget {
  const _StatusNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Container(
        decoration: BoxDecoration(
          color: palette.cardSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: palette.hairline),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Text(
          message,
          style: theme.textTheme.bodySmall?.copyWith(
            color: palette.mutedInk,
          ),
        ),
      ),
    );
  }
}

class _EmptyAnalytics extends StatelessWidget {
  const _EmptyAnalytics({required this.onExploreDemo});

  final VoidCallback onExploreDemo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AnalyticsPalette.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandLogo(size: 56),
              const SizedBox(height: 20),
              Text(
                'No spending insights yet',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Once you add a few subscriptions, your 12-month cash flow, '
                'category breakdown, and top spenders will appear here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.mutedInk,
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: onExploreDemo,
                child: const Text('Explore with sample data'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
