import '../../core/constants/app_enums.dart';
import 'bill_line_item.dart';

class AiDocumentDraft {
  const AiDocumentDraft({
    required this.type,
    required this.clientName,
    required this.clientEmail,
    required this.clientPhone,
    required this.clientAddress,
    required this.currencyCode,
    required this.issueDate,
    this.dueDate,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.bankDetails,
    required this.notes,
    required this.termsAndConditions,
    required this.items,
    required this.amountPaid,
    required this.balanceDue,
    required this.additionalDiscount,
    required this.additionalTax,
    required this.shippingFee,
    required this.missingFields,
  });

  final DocumentType type;
  final String clientName;
  final String clientEmail;
  final String clientPhone;
  final String clientAddress;
  final String currencyCode;
  final DateTime issueDate;
  final DateTime? dueDate;
  final PaymentStatus paymentStatus;
  final String paymentMethod;
  final String bankDetails;
  final String notes;
  final String termsAndConditions;
  final List<BillLineItem> items;
  final double amountPaid;
  final double balanceDue;
  final double additionalDiscount;
  final double additionalTax;
  final double shippingFee;
  final List<String> missingFields;

  factory AiDocumentDraft.fromJson(Map<String, dynamic> json) {
    final draft = (json['draft'] as Map?)?.cast<String, dynamic>() ?? json;
    final typeWire = draft['type'] as String? ?? 'invoice';
    return AiDocumentDraft(
      type: typeWire == 'receipt' ? DocumentType.receipt : DocumentType.invoice,
      clientName: draft['clientName'] as String? ?? '',
      clientEmail: draft['clientEmail'] as String? ?? '',
      clientPhone: draft['clientPhone'] as String? ?? '',
      clientAddress: draft['clientAddress'] as String? ?? '',
      currencyCode: draft['currencyCode'] as String? ?? 'NGN',
      issueDate: DateTime.tryParse(draft['issueDate'] as String? ?? '') ?? DateTime.now(),
      dueDate: DateTime.tryParse(draft['dueDate'] as String? ?? ''),
      paymentStatus: PaymentStatus.values.firstWhere(
        (value) => value.name == (draft['paymentStatus'] as String? ?? '').toLowerCase(),
        orElse: () => PaymentStatus.unpaid,
      ),
      paymentMethod: draft['paymentMethod'] as String? ?? '',
      bankDetails: draft['bankDetails'] as String? ?? '',
      notes: draft['notes'] as String? ?? '',
      termsAndConditions: draft['termsAndConditions'] as String? ?? '',
      items: ((draft['items'] as List?) ?? const [])
          .map((item) => BillLineItem.fromJson((item as Map).cast<String, dynamic>()))
          .toList(),
      amountPaid: (draft['amountPaid'] as num? ?? 0).toDouble(),
      balanceDue: (draft['balanceDue'] as num? ?? 0).toDouble(),
      additionalDiscount: (draft['additionalDiscount'] as num? ?? 0).toDouble(),
      additionalTax: (draft['additionalTax'] as num? ?? 0).toDouble(),
      shippingFee: (draft['shippingFee'] as num? ?? 0).toDouble(),
      missingFields: ((json['missingFields'] as List?) ?? const []).map((item) => '$item').toList(),
    );
  }
}
