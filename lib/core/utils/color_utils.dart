import 'package:flutter/material.dart';

extension ColorHexX on Color {
  String toHex() {
    final value = toARGB32().toRadixString(16).padLeft(8, '0');
    return '#${value.substring(2).toUpperCase()}';
  }
}

Color colorFromHex(String hex) {
  final normalized = hex.replaceAll('#', '');
  final buffer = StringBuffer();
  if (normalized.length == 6) {
    buffer.write('ff');
  }
  buffer.write(normalized);
  return Color(int.parse(buffer.toString(), radix: 16));
}
