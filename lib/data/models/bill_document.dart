import '../../core/constants/app_enums.dart';
import 'bill_line_item.dart';
import 'custom_field.dart';
import 'placed_element.dart';

class BillDocument {
  const BillDocument({
    required this.id,
    required this.type,
    required this.documentNumber,
    required this.issueDate,
    required this.createdAt,
    required this.updatedAt,
    this.clientName = '',
    this.clientEmail = '',
    this.clientPhone = '',
    this.clientAddress = '',
    this.dueDate,
    this.currencyCode = 'NGN',
    this.items = const [],
    this.additionalDiscount = 0,
    this.additionalTax = 0,
    this.shippingFee = 0,
    this.paymentStatus = PaymentStatus.unpaid,
    this.paymentMethod = 'Bank Transfer',
    this.bankDetails = '',
    this.paymentLink = '',
    this.notes = '',
    this.termsAndConditions = '',
    this.customFields = const [],
    this.elements = const [],
    this.amountPaid = 0,
    this.balanceDue = 0,
    this.isDraft = true,
    this.templateId = 'minimal-pro',
  });

  final String id;
  final DocumentType type;
  final String documentNumber;
  final String clientName;
  final String clientEmail;
  final String clientPhone;
  final String clientAddress;
  final DateTime issueDate;
  final DateTime? dueDate;
  final String currencyCode;
  final List<BillLineItem> items;
  final double additionalDiscount;
  final double additionalTax;
  final double shippingFee;
  final PaymentStatus paymentStatus;
  final String paymentMethod;
  final String bankDetails;
  final String paymentLink;
  final String notes;
  final String termsAndConditions;
  final List<CustomField> customFields;
  final List<PlacedElement> elements;
  final double amountPaid;
  final double balanceDue;
  final bool isDraft;
  final String templateId;
  final DateTime createdAt;
  final DateTime updatedAt;

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get grandTotal =>
      subtotal - additionalDiscount + additionalTax + shippingFee;

  BillDocument copyWith({
    String? id,
    DocumentType? type,
    String? documentNumber,
    String? clientName,
    String? clientEmail,
    String? clientPhone,
    String? clientAddress,
    DateTime? issueDate,
    DateTime? dueDate,
    String? currencyCode,
    List<BillLineItem>? items,
    double? additionalDiscount,
    double? additionalTax,
    double? shippingFee,
    PaymentStatus? paymentStatus,
    String? paymentMethod,
    String? bankDetails,
    String? paymentLink,
    String? notes,
    String? termsAndConditions,
    List<CustomField>? customFields,
    List<PlacedElement>? elements,
    double? amountPaid,
    double? balanceDue,
    bool? isDraft,
    String? templateId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BillDocument(
      id: id ?? this.id,
      type: type ?? this.type,
      documentNumber: documentNumber ?? this.documentNumber,
      clientName: clientName ?? this.clientName,
      clientEmail: clientEmail ?? this.clientEmail,
      clientPhone: clientPhone ?? this.clientPhone,
      clientAddress: clientAddress ?? this.clientAddress,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      currencyCode: currencyCode ?? this.currencyCode,
      items: items ?? this.items,
      additionalDiscount: additionalDiscount ?? this.additionalDiscount,
      additionalTax: additionalTax ?? this.additionalTax,
      shippingFee: shippingFee ?? this.shippingFee,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      bankDetails: bankDetails ?? this.bankDetails,
      paymentLink: paymentLink ?? this.paymentLink,
      notes: notes ?? this.notes,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      customFields: customFields ?? this.customFields,
      elements: elements ?? this.elements,
      amountPaid: amountPaid ?? this.amountPaid,
      balanceDue: balanceDue ?? this.balanceDue,
      isDraft: isDraft ?? this.isDraft,
      templateId: templateId ?? this.templateId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'documentNumber': documentNumber,
        'clientName': clientName,
        'clientEmail': clientEmail,
        'clientPhone': clientPhone,
        'clientAddress': clientAddress,
        'issueDate': issueDate.toIso8601String(),
        'dueDate': dueDate?.toIso8601String(),
        'currencyCode': currencyCode,
        'items': items.map((item) => item.toJson()).toList(),
        'additionalDiscount': additionalDiscount,
        'additionalTax': additionalTax,
        'shippingFee': shippingFee,
        'paymentStatus': paymentStatus.name,
        'paymentMethod': paymentMethod,
        'bankDetails': bankDetails,
        'paymentLink': paymentLink,
        'notes': notes,
        'termsAndConditions': termsAndConditions,
        'customFields': customFields.map((field) => field.toJson()).toList(),
        'elements': elements.map((element) => element.toJson()).toList(),
        'amountPaid': amountPaid,
        'balanceDue': balanceDue,
        'isDraft': isDraft,
        'templateId': templateId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory BillDocument.fromJson(Map<dynamic, dynamic> json) => BillDocument(
        id: json['id'] as String? ?? '',
        type: DocumentType.values.firstWhere(
          (value) => value.name == json['type'],
          orElse: () => DocumentType.invoice,
        ),
        documentNumber: json['documentNumber'] as String? ?? '',
        clientName: json['clientName'] as String? ?? '',
        clientEmail: json['clientEmail'] as String? ?? '',
        clientPhone: json['clientPhone'] as String? ?? '',
        clientAddress: json['clientAddress'] as String? ?? '',
        issueDate: DateTime.tryParse(json['issueDate'] as String? ?? '') ??
            DateTime.now(),
        dueDate: DateTime.tryParse(json['dueDate'] as String? ?? ''),
        currencyCode: json['currencyCode'] as String? ?? 'NGN',
        items: ((json['items'] as List<dynamic>?) ?? const [])
            .map((item) => BillLineItem.fromJson(item as Map<dynamic, dynamic>))
            .toList(),
        additionalDiscount:
            (json['additionalDiscount'] as num? ?? 0).toDouble(),
        additionalTax: (json['additionalTax'] as num? ?? 0).toDouble(),
        shippingFee: (json['shippingFee'] as num? ?? 0).toDouble(),
        paymentStatus: PaymentStatus.values.firstWhere(
          (value) => value.name == json['paymentStatus'],
          orElse: () => PaymentStatus.unpaid,
        ),
        paymentMethod: json['paymentMethod'] as String? ?? 'Bank Transfer',
        bankDetails: json['bankDetails'] as String? ?? '',
        paymentLink: json['paymentLink'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        termsAndConditions: json['termsAndConditions'] as String? ?? '',
        customFields: ((json['customFields'] as List<dynamic>?) ?? const [])
            .map(
                (field) => CustomField.fromJson(field as Map<dynamic, dynamic>))
            .toList(),
        elements: ((json['elements'] as List<dynamic>?) ?? const [])
            .map((element) =>
                PlacedElement.fromJson(element as Map<dynamic, dynamic>))
            .toList(),
        amountPaid: (json['amountPaid'] as num? ?? 0).toDouble(),
        balanceDue: (json['balanceDue'] as num? ?? 0).toDouble(),
        isDraft: json['isDraft'] as bool? ?? true,
        templateId: json['templateId'] as String? ?? 'minimal-pro',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
