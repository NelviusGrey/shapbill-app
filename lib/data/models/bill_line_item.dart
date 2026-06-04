class BillLineItem {
  const BillLineItem({
    required this.id,
    this.name = '',
    this.description = '',
    this.quantity = 1,
    this.unitPrice = 0,
    this.discount = 0,
    this.tax = 0,
  });

  final String id;
  final String name;
  final String description;
  final double quantity;
  final double unitPrice;
  final double discount;
  final double tax;

  double get total => (quantity * unitPrice) - discount + tax;

  BillLineItem copyWith({
    String? id,
    String? name,
    String? description,
    double? quantity,
    double? unitPrice,
    double? discount,
    double? tax,
  }) {
    return BillLineItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'quantity': quantity,
        'unitPrice': unitPrice,
        'discount': discount,
        'tax': tax,
      };

  factory BillLineItem.fromJson(Map<dynamic, dynamic> json) => BillLineItem(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        quantity: (json['quantity'] as num? ?? 1).toDouble(),
        unitPrice: (json['unitPrice'] as num? ?? 0).toDouble(),
        discount: (json['discount'] as num? ?? 0).toDouble(),
        tax: (json['tax'] as num? ?? 0).toDouble(),
      );
}
