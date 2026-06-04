import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/bill_document.dart';
import '../../shared/components/document_preview_screen.dart';
import '../../shared/widgets/app_text_field.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/section_header.dart';
import '../app/app_providers.dart';
import '../invoice/invoice_editor_screen.dart';
import '../receipt/receipt_editor_screen.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final _searchController = TextEditingController();
  String _filter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final documents = ref.watch(documentsControllerProvider);
    final query = _searchController.text.toLowerCase();
    final filtered = documents.where((document) {
      final matchesQuery = document.clientName.toLowerCase().contains(query) ||
          document.documentNumber.toLowerCase().contains(query);
      final matchesFilter = switch (_filter) {
        'Invoices' => document.type == DocumentType.invoice,
        'Receipts' => document.type == DocumentType.receipt,
        'Drafts' => document.isDraft,
        'Paid' => document.paymentStatus == PaymentStatus.paid,
        'Unpaid' => document.paymentStatus == PaymentStatus.unpaid,
        'Partial' => document.paymentStatus == PaymentStatus.partial,
        _ => true,
      };
      return matchesQuery && matchesFilter;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(
          title: 'History',
          subtitle: 'Search, filter, duplicate, export, and manage every document.',
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Search by client or number',
          controller: _searchController,
          prefixIcon: Icons.search_rounded,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 42,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: ['All', 'Invoices', 'Receipts', 'Drafts', 'Paid', 'Unpaid', 'Partial']
                .map(
                  (value) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: _filter == value,
                      label: Text(value),
                      onSelected: (_) => setState(() => _filter = value),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          const EmptyState(
            title: 'No documents found',
            description: 'Try another filter or create a new receipt or invoice.',
            icon: Icons.manage_search_rounded,
          )
        else
          ...filtered.map((document) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _HistoryTile(document: document),
              )),
      ],
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.document});

  final BillDocument document;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassCard(
      borderRadius: 24,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(document.documentNumber, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(width: 8),
                    _StatusPill(label: document.isDraft ? 'DRAFT' : document.paymentStatus.name.toUpperCase()),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${document.clientName} - ${formatCurrency(document.grandTotal, currencyCode: document.currencyCode)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Issued ${formatDate(document.issueDate)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'preview') {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => DocumentPreviewScreen(document: document)),
                );
                return;
              }
              if (value == 'duplicate') {
                await ref.read(documentsControllerProvider.notifier).duplicate(document);
                return;
              }
              if (value == 'delete') {
                await ref.read(documentsControllerProvider.notifier).delete(document.id);
                return;
              }

              final route = document.type == DocumentType.invoice
                  ? MaterialPageRoute(builder: (_) => InvoiceEditorScreen(initialDocument: document))
                  : MaterialPageRoute(builder: (_) => ReceiptEditorScreen(initialDocument: document));
              Navigator.of(context).push(route);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'preview', child: Text('Export again')),
              PopupMenuItem(value: 'edit', child: Text('Edit document')),
              PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
              PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.62),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}
