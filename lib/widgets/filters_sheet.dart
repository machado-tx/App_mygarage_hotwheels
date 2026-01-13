import 'package:flutter/material.dart';
import '../models/car_model.dart';
import 'car_card.dart';

class FiltersState {
  final String? mattelLot; // A/B/C... (null = todos)
  final CarLot? category;  // null = todas

  const FiltersState({this.mattelLot, this.category});

  FiltersState copyWith({
    String? mattelLot,
    CarLot? category,
    bool clearLot = false,
    bool clearCategory = false,
  }) {
    return FiltersState(
      mattelLot: clearLot ? null : (mattelLot ?? this.mattelLot),
      category: clearCategory ? null : (category ?? this.category),
    );
  }
}

class FiltersSheet extends StatefulWidget {
  final FiltersState initial;

  const FiltersSheet({super.key, required this.initial});

  @override
  State<FiltersSheet> createState() => _FiltersSheetState();
}

class _FiltersSheetState extends State<FiltersSheet> {
  late final TextEditingController _lotCtrl;
  CarLot? _category;

  @override
  void initState() {
    super.initState();
    _lotCtrl = TextEditingController(text: widget.initial.mattelLot ?? '');
    _category = widget.initial.category;
  }

  @override
  void dispose() {
    _lotCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Filtros', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 16),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Lote (Mattel)', style: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _lotCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                hintText: 'Ex.: A, B, C...',
                filled: true,
                fillColor: Color(0xFF1B1B1B),
                border: OutlineInputBorder(borderSide: BorderSide.none),
              ),
            ),

            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Categoria', style: TextStyle(color: Colors.white70)),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ChoiceChip(
                  label: const Text('Todas'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                ...CarLot.values.map(
                      (c) => ChoiceChip(
                    label: Text(categoryLabel(c)),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, const FiltersState()),
                    child: const Text('Limpar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      final lot = _lotCtrl.text.trim().toUpperCase();
                      Navigator.pop(
                        context,
                        FiltersState(
                          mattelLot: lot.isEmpty ? null : lot,
                          category: _category,
                        ),
                      );
                    },
                    child: const Text('Aplicar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
