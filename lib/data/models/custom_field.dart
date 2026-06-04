class CustomField {
  const CustomField({required this.label, required this.value});

  final String label;
  final String value;

  CustomField copyWith({String? label, String? value}) {
    return CustomField(
      label: label ?? this.label,
      value: value ?? this.value,
    );
  }

  Map<String, dynamic> toJson() => {
        'label': label,
        'value': value,
      };

  factory CustomField.fromJson(Map<dynamic, dynamic> json) => CustomField(
        label: json['label'] as String? ?? '',
        value: json['value'] as String? ?? '',
      );
}
