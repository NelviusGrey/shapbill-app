import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_colors.dart';
import '../../data/models/placed_element.dart';
import '../../shared/widgets/glass_card.dart';
import '../../shared/widgets/section_header.dart';

class ElementsScreen extends ConsumerStatefulWidget {
  const ElementsScreen({super.key});

  @override
  ConsumerState<ElementsScreen> createState() => _ElementsScreenState();
}

class _ElementsScreenState extends ConsumerState<ElementsScreen> {
  static const _uuid = Uuid();

  final List<PlacedElement> _placed = [];

  final List<PlacedElement> _catalog = const [
    PlacedElement(id: 'paid', label: 'PAID'),
    PlacedElement(id: 'received', label: 'Payment Received'),
    PlacedElement(id: 'approved', label: 'APPROVED'),
    PlacedElement(id: 'pending', label: 'PENDING'),
    PlacedElement(id: 'overdue', label: 'OVERDUE'),
    PlacedElement(id: 'thank-you', label: 'Thank You'),
    PlacedElement(id: 'signature', label: 'Signature Block'),
    PlacedElement(id: 'qr', label: 'QR Placeholder'),
    PlacedElement(id: 'divider', label: 'Divider Line'),
    PlacedElement(id: 'seal', label: 'Business Seal'),
    PlacedElement(id: 'icon-pack', label: 'Small Icons'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SectionHeader(
          title: 'Elements',
          subtitle:
              'Drop in stamps, notes, signature blocks, and decorative helpers for richer documents.',
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _catalog.map(
            (element) {
              return ActionChip(
                label: Text(element.label),
                onPressed: () {
                  setState(() {
                    _placed.add(
                      element.copyWith(
                          id: _uuid.v4(),
                          x: 30 + (_placed.length * 14),
                          y: 40 + (_placed.length * 10)),
                    );
                  });
                },
              );
            },
          ).toList(),
        ),
        const SizedBox(height: 18),
        GlassCard(
          child: SizedBox(
            height: 380,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      color: Colors.white.withValues(alpha: 0.52),
                    ),
                  ),
                ),
                if (_placed.isEmpty)
                  const Center(
                    child: Text('Tap any element above to place it here.'),
                  ),
                ..._placed.map(
                  (element) => Positioned(
                    left: element.x,
                    top: element.y,
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        setState(() {
                          final index = _placed
                              .indexWhere((item) => item.id == element.id);
                          _placed[index] = element.copyWith(
                            x: (element.x + details.delta.dx).clamp(0, 250),
                            y: (element.y + details.delta.dy).clamp(0, 300),
                          );
                        });
                      },
                      onDoubleTap: () {
                        setState(() => _placed
                            .removeWhere((item) => item.id == element.id));
                      },
                      onTap: () => _showScaleDialog(element),
                      child: Transform.scale(
                        scale: element.scale,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.emerald,
                                AppColors.deepEmerald
                              ],
                            ),
                          ),
                          child: Text(
                            element.label,
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                    ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showScaleDialog(PlacedElement element) async {
    var current = element.scale;
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Resize ${element.label}'),
        content: StatefulBuilder(
          builder: (context, setStateDialog) => Slider(
            value: current,
            min: 0.7,
            max: 1.8,
            divisions: 11,
            onChanged: (value) => setStateDialog(() => current = value),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final index =
                    _placed.indexWhere((item) => item.id == element.id);
                _placed[index] = element.copyWith(scale: current);
              });
              Navigator.of(context).pop();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }
}
