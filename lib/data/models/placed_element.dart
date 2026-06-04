class PlacedElement {
  const PlacedElement({
    required this.id,
    required this.label,
    this.x = 48,
    this.y = 48,
    this.scale = 1,
  });

  final String id;
  final String label;
  final double x;
  final double y;
  final double scale;

  PlacedElement copyWith({
    String? id,
    String? label,
    double? x,
    double? y,
    double? scale,
  }) {
    return PlacedElement(
      id: id ?? this.id,
      label: label ?? this.label,
      x: x ?? this.x,
      y: y ?? this.y,
      scale: scale ?? this.scale,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'x': x,
        'y': y,
        'scale': scale,
      };

  factory PlacedElement.fromJson(Map<dynamic, dynamic> json) => PlacedElement(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        x: (json['x'] as num? ?? 48).toDouble(),
        y: (json['y'] as num? ?? 48).toDouble(),
        scale: (json['scale'] as num? ?? 1).toDouble(),
      );
}
