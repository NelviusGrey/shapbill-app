import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/stat_card.dart';
import '../app/app_providers.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final documents = ref.watch(documentsControllerProvider);

    final totalRevenue =
        documents.fold<double>(0, (sum, doc) => sum + doc.grandTotal);
    final paidInvoices = documents
        .where((doc) =>
            doc.type == DocumentType.invoice &&
            doc.paymentStatus == PaymentStatus.paid)
        .length;
    final unpaidInvoices = documents
        .where((doc) =>
            doc.type == DocumentType.invoice &&
            doc.paymentStatus != PaymentStatus.paid)
        .length;
    final receipts =
        documents.where((doc) => doc.type == DocumentType.receipt).length;
    final pendingBalances =
        documents.fold<double>(0, (sum, doc) => sum + doc.balanceDue);
    final invoiceDocs =
        documents.where((doc) => doc.type == DocumentType.invoice).toList();
    final collectionRate =
        invoiceDocs.isEmpty ? 0.0 : paidInvoices / invoiceDocs.length;
    final averageDocumentValue =
        documents.isEmpty ? 0.0 : totalRevenue / documents.length;
    final clientCounts = <String, int>{};
    final templateUsage = <String, int>{};
    final isWide = MediaQuery.sizeOf(context).width > 760;

    for (final document in documents) {
      clientCounts.update(document.clientName, (value) => value + 1,
          ifAbsent: () => 1);
      templateUsage.update(document.templateId, (value) => value + 1,
          ifAbsent: () => 1);
    }

    final chartData = List.generate(6, (index) {
      final monthDate =
          DateTime(DateTime.now().year, DateTime.now().month - (5 - index), 1);
      final total = documents
          .where((doc) =>
              doc.issueDate.month == monthDate.month &&
              doc.issueDate.year == monthDate.year)
          .fold<double>(0, (sum, doc) => sum + doc.grandTotal);
      return _ChartDatum(month: formatMonth(monthDate), value: total);
    });

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(
          title: 'Analytics',
          subtitle:
              'See revenue flow, unpaid exposure, template usage, and client momentum at a glance.',
        ),
        const SizedBox(height: 18),
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: isWide ? 4 : 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: isWide ? 1.12 : 0.9,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            StatCard(
                label: 'Total revenue',
                value: formatCurrency(totalRevenue,
                    currencyCode: profile.defaultCurrency),
                icon: Icons.trending_up_rounded),
            StatCard(
                label: 'Paid invoices',
                value: '$paidInvoices',
                icon: Icons.task_alt_rounded,
                highlight: const [Color(0xFF18794E), Color(0xFF0C4A34)]),
            StatCard(
                label: 'Unpaid invoices',
                value: '$unpaidInvoices',
                icon: Icons.schedule_rounded,
                highlight: const [Color(0xFFB45309), Color(0xFF78350F)]),
            StatCard(
                label: 'Receipts',
                value: '$receipts',
                icon: Icons.receipt_rounded,
                highlight: const [Color(0xFF0E7490), Color(0xFF164E63)]),
          ],
        ),
        const SizedBox(height: 18),
        if (documents.isEmpty)
          const EmptyState(
            title: 'No analytics yet',
            description:
                'Create your first invoice or receipt and ShapBill will turn the activity into clean performance insight.',
            icon: Icons.auto_graph_rounded,
          )
        else
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Performance snapshot',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _InsightChip(
                        label: 'Collection rate',
                        value: '${(collectionRate * 100).round()}%'),
                    _InsightChip(
                      label: 'Avg document',
                      value: formatCurrency(averageDocumentValue,
                          currencyCode: profile.defaultCurrency),
                    ),
                    _InsightChip(
                      label: 'Pending balances',
                      value: formatCurrency(pendingBalances,
                          currencyCode: profile.defaultCurrency),
                    ),
                  ],
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Monthly transaction graph',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: BarChart(
                  BarChartData(
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= chartData.length) {
                              return const SizedBox.shrink();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(chartData[index].month,
                                  style: Theme.of(context).textTheme.bodySmall),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: chartData
                        .asMap()
                        .entries
                        .map(
                          (entry) => BarChartGroupData(
                            x: entry.key,
                            barRods: [
                              BarChartRodData(
                                toY: entry.value.value == 0
                                    ? 1
                                    : entry.value.value,
                                width: 22,
                                borderRadius: BorderRadius.circular(10),
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.emerald,
                                    AppColors.deepEmerald
                                  ],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                              ),
                            ],
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Top clients',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...clientCounts.entries.take(4).map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${entry.key} - ${entry.value} documents'),
                    ),
                  ),
              const SizedBox(height: 16),
              Text('Most used templates',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              ...templateUsage.entries.take(4).map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('${entry.key} - ${entry.value} uses'),
                    ),
                  ),
              const SizedBox(height: 16),
              Text('Pending balances',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                formatCurrency(pendingBalances,
                    currencyCode: profile.defaultCurrency),
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(color: AppColors.deepEmerald),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _InsightChip extends StatelessWidget {
  const _InsightChip({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: Colors.white.withValues(alpha: 0.34),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

class _ChartDatum {
  const _ChartDatum({required this.month, required this.value});

  final String month;
  final double value;
}
