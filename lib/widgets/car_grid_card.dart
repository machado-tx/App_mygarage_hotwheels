import 'dart:io';
import 'package:flutter/material.dart';
import '../models/car_model.dart';
import 'car_card.dart';

class CarGridCard extends StatelessWidget {
  final CarModel car;
  const CarGridCard({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    final thumbPath = car.imagePaths.isNotEmpty ? car.imagePaths.first : null;
    final mattelLot = car.mattelLot.isEmpty ? '-' : car.mattelLot;

    final palette = _palette(car.lot);

    return Container(
      decoration: BoxDecoration(
        color: palette.bg,
        borderRadius: BorderRadius.circular(16),
        border: palette.border == null ? null : Border.all(color: palette.border!, width: 1.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // imagem
            Expanded(
              child: Container(
                width: double.infinity,
                color: const Color(0xFF2A2A2A),
                child: thumbPath == null
                    ? const Center(
                  child: Icon(Icons.directions_car, color: Colors.white54, size: 36),
                )
                    : Image.file(
                  File(thumbPath),
                  fit: BoxFit.cover,
                  cacheWidth: 900,
                  filterQuality: FilterQuality.medium,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image, color: Colors.white54, size: 36),
                  ),
                ),
              ),
            ),

            // texto
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    car.name.toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _pill('Lote: $mattelLot', tint: palette.pillTint),
                      _pill(categoryLabel(car.lot), tint: palette.pillTint),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _pill(String text, {Color? tint}) {
    final base = const Color(0xFF2A2A2A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: tint == null ? base : Color.alphaBlend(tint.withOpacity(0.18), base),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12, color: Colors.white70)),
    );
  }

  _Palette _palette(CarLot lot) {
    switch (lot) {
      case CarLot.superth:
        return _Palette(
          bg: const Color(0xFF2B240F),
          border: const Color(0xFFB8892A),
          pillTint: const Color(0xFFB8892A),
        );
      case CarLot.thunter:
        return _Palette(
          bg: const Color(0xFF2A1212),
          border: const Color(0xFFB63A3A),
          pillTint: const Color(0xFFB63A3A),
        );
      case CarLot.normal:
        return const _Palette(bg: Color(0xFF1B1B1B), border: null, pillTint: null);
    }
  }
}

class _Palette {
  final Color bg;
  final Color? border;
  final Color? pillTint;
  const _Palette({required this.bg, required this.border, required this.pillTint});
}
