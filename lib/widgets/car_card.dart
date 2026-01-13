import 'dart:io';
import 'package:flutter/material.dart';
import '../models/car_model.dart';

String categoryLabel(CarLot lot) {
  switch (lot) {
    case CarLot.normal:
      return 'Normal';
    case CarLot.thunter:
      return 'T-Hunter';
    case CarLot.superth:
      return 'SuperTH';
  }
}

class CarCard extends StatelessWidget {
  final CarModel car;
  const CarCard({super.key, required this.car});

  @override
  Widget build(BuildContext context) {
    final thumbPath = car.imagePaths.isNotEmpty ? car.imagePaths.first : null;
    final mattelLot = car.mattelLot.isEmpty ? '-' : car.mattelLot;

    final colors = _cardColors(car.lot);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(16),
        border: colors.border == null ? null : Border.all(color: colors.border!, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // IMAGEM GRANDE
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Container(
              height: 170,
              width: double.infinity,
              color: const Color(0xFF2A2A2A),
              child: thumbPath == null
                  ? const Center(
                child: Icon(Icons.directions_car, color: Colors.white54, size: 40),
              )
                  : Image.file(
                File(thumbPath),
                fit: BoxFit.cover,
                cacheWidth: 1200, // performance sem crash
                filterQuality: FilterQuality.medium,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.broken_image, color: Colors.white54, size: 40),
                ),
              ),
            ),
          ),

          // TEXTO + CHIPS
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  car.name.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _pill('Lote: $mattelLot', tint: colors.pillTint),
                    _pill(categoryLabel(car.lot), tint: colors.pillTint),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _pill(String text, {Color? tint}) {
    final base = const Color(0xFF2A2A2A);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tint == null ? base : Color.alphaBlend(tint.withOpacity(0.18), base),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12.5, color: Colors.white70),
      ),
    );
  }

  _CardPalette _cardColors(CarLot lot) {
    switch (lot) {
      case CarLot.superth:
        return _CardPalette(
          bg: const Color(0xFF2B240F), // dourado escuro
          border: const Color(0xFFB8892A),
          pillTint: const Color(0xFFB8892A),
        );
      case CarLot.thunter:
        return _CardPalette(
          bg: const Color(0xFF2A1212), // vermelho escuro
          border: const Color(0xFFB63A3A),
          pillTint: const Color(0xFFB63A3A),
        );
      case CarLot.normal:
        return const _CardPalette(
          bg: Color(0xFF1B1B1B),
          border: null,
          pillTint: null,
        );
    }
  }
}

class _CardPalette {
  final Color bg;
  final Color? border;
  final Color? pillTint;
  const _CardPalette({required this.bg, required this.border, required this.pillTint});
}
