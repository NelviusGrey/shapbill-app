import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/bill_document.dart';
import '../../shared/components/document_preview_screen.dart';
import '../../shared/components/quick_action_tile.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/stat_card.dart';
import '../app/app_providers.dart';
import '../invoice/invoice_editor_screen.dart';
import '../receipt/receipt_editor_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    super.key,
    required this.onNavigate,
  });

  final ValueChanged<ShellDestination> onNavigate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileControllerProvider);
    final totals = ref.watch(dashboardTotalsProvider);
    final documents = ref.watch(documentsControllerProvider);
    final isWide = MediaQuery.sizeOf(context).width > 860;
    final isCompact = MediaQuery.sizeOf(context).width < 420;
    final businessName = profile.businessName.trim().isEmpty
        ? 'your business'
        : profile.businessName.trim();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        GlassCard(
          borderRadius: 34,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Hello, $businessName',
                            style: Theme.of(context).textTheme.headlineMedium),
                        const SizedBox(height: 8),
                        Text(
                          'Run your billing with speed, better design, and calmer follow-through.',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: AppColors.softGold.withValues(alpha: 0.16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('This month',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 4),
                        Text(
                          formatCurrency(totals.totalValue,
                              currencyCode: profile.defaultCurrency),
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(color: AppColors.deepEmerald),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.visibility_off_rounded,
                            color: AppColors.deepEmerald, size: 18),
                        const SizedBox(width: 8),
                        Text('Zero ads',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0F9B6F),
                      Color(0xFF043B2E),
                    ],
                  ),
                ),
                child: Flex(
                  direction: isCompact ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: isCompact
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: isCompact ? 0 : 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI suggestion',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.84),
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            totals.unpaidValue > 0
                                ? 'You have unpaid invoices. Open AI Assistant to draft a polite payment reminder.'
                                : 'Revenue looks healthy. Try a new template to refresh your next document batch.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                        width: isCompact ? 0 : 12, height: isCompact ? 12 : 0),
                    FilledButton.tonalIcon(
                      onPressed: () => onNavigate(ShellDestination.aiAssistant),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Open AI'),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
              label: 'Monthly revenue',
              value: formatCurrency(totals.totalValue,
                  currencyCode: profile.defaultCurrency),
              icon: Icons.account_balance_wallet_rounded,
            ),
            StatCard(
              label: 'Total invoices',
              value: '${totals.invoiceCount}',
              icon: Icons.description_rounded,
              highlight: const [Color(0xFF0E7490), Color(0xFF164E63)],
            ),
            StatCard(
              label: 'Total receipts',
              value: '${totals.receiptCount}',
              icon: Icons.receipt_long_rounded,
              highlight: const [Color(0xFF5B8C2A), Color(0xFF2C5C16)],
            ),
            StatCard(
              label: 'Unpaid invoices',
              value: formatCurrency(totals.unpaidValue,
                  currencyCode: profile.defaultCurrency),
              icon: Icons.warning_amber_rounded,
              highlight: const [Color(0xFFE7A93B), Color(0xFFA16207)],
            ),
          ],
        ),
        const SizedBox(height: 18),
        const SectionHeader(
          title: 'Quick actions',
          subtitle: 'Jump into the work that keeps revenue moving.',
        ),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          crossAxisCount: isWide ? 3 : 1,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: isWide ? 1.7 : 2.3,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            QuickActionTile(
              icon: Icons.post_add_rounded,
              title: 'Create Invoice',
              subtitle: 'Build a professional invoice with live preview.',
              onTap: () => onNavigate(ShellDestination.createInvoice),
            ),
            QuickActionTile(
              icon: Icons.point_of_sale_rounded,
              title: 'Create Receipt',
              subtitle: 'Capture paid transactions and share instantly.',
              onTap: () => onNavigate(ShellDestination.createReceipt),
            ),
            QuickActionTile(
              icon: Icons.auto_awesome_rounded,
              title: 'Open AI Assistant',
              subtitle: 'Generate notes, reminders, and design suggestions.',
              onTap: () => onNavigate(ShellDestination.aiAssistant),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const SectionHeader(
          title: 'Recent documents',
          subtitle: 'Your latest invoices, receipts, and drafts.',
        ),
        const SizedBox(height: 14),
        if (documents.isEmpty)
          const EmptyState(
            title: 'Nothing created yet',
            description:
                'Start with a new invoice or receipt and your recent activity will show up here.',
            icon: Icons.note_add_rounded,
          )
        else
          ...documents.take(5).map(
                (document) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _DocumentTile(document: document),
                ),
              ),
      ],
    );
  }
}

class _DocumentTile extends ConsumerWidget {
  const _DocumentTile({required this.document});

  final BillDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isInvoice = document.type == DocumentType.invoice;
    return GlassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 24,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: isInvoice
                    ? const [AppColors.emerald, AppColors.deepEmerald]
                    : const [Color(0xFF0E7490), Color(0xFF164E63)],
              ),
            ),
            child: Icon(
              isInvoice
                  ? Icons.description_rounded
                  : Icons.receipt_long_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(document.documentNumber,
                        style: Theme.of(context).textTheme.titleMedium),
                    _StatusChip(
                        label: document.isDraft
                            ? 'Draft'
                            : document.paymentStatus.name.toUpperCase()),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${document.clientName} - ${formatCurrency(document.grandTotal, currencyCode: document.currencyCode)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'preview') {
                Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) =>
                          DocumentPreviewScreen(document: document)),
                );
              } else if (value == 'edit') {
                final route = isInvoice
                    ? MaterialPageRoute(
                        builder: (_) =>
                            InvoiceEditorScreen(initialDocument: document))
                    : MaterialPageRoute(
                        builder: (_) =>
                            ReceiptEditorScreen(initialDocument: document));
                Navigator.of(context).push(route);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'preview', child: Text('Preview')),
              PopupMenuItem(value: 'edit', child: Text('Edit')),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.softGold.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.deepEmerald,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}
