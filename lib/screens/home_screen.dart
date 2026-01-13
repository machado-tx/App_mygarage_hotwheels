import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/car_model.dart';
import '../services/storage_service.dart';
import '../widgets/car_card.dart';
import '../widgets/filters_sheet.dart';
import 'add_car_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Box<CarModel> box;

  final _searchCtrl = TextEditingController();
  FiltersState _filters = const FiltersState();

  @override
  void initState() {
    super.initState();
    box = Hive.box<CarModel>('cars_box');
    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matches(CarModel c) {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      if (!c.name.toLowerCase().contains(q)) return false;
    }

    final lotFilter = (_filters.mattelLot ?? '').trim().toUpperCase();
    if (lotFilter.isNotEmpty) {
      if (c.mattelLot.toUpperCase() != lotFilter) return false;
    }

    if (_filters.category != null && c.lot != _filters.category) return false;

    return true;
  }

  Future<void> _openFilters() async {
    final result = await showModalBottomSheet<FiltersState>(
      context: context,
      backgroundColor: const Color(0xFF0E0E0E),
      isScrollControlled: true,
      builder: (_) => FiltersSheet(initial: _filters),
    );
    if (result == null) return;
    setState(() => _filters = result);
  }

  Future<void> _addCar() async {
    final created = await Navigator.push<CarModel>(
      context,
      MaterialPageRoute(builder: (_) => const AddCarScreen()),
    );
    if (created == null) return;
    await box.put(created.id, created);
  }

  Future<void> _editCar(CarModel car) async {
    final updated = await Navigator.push<CarModel>(
      context,
      MaterialPageRoute(builder: (_) => AddCarScreen(car: car)),
    );
    if (updated == null) return;
    await box.put(updated.id, updated);
  }

  Future<void> _deleteCar(CarModel car) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Excluir carro'),
        content: Text('Deseja excluir "${car.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
        ],
      ),
    );

    if (confirm == true) {
      await box.delete(car.id);
      await StorageService.deleteImages(car.imagePaths);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lotChip = (_filters.mattelLot ?? '').trim();
    final catChip = _filters.category;

    return Scaffold(
      backgroundColor: const Color(0xFF0E0E0E),
      appBar: AppBar(
        title: const Text('MY GARAGE', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Filtros',
            onPressed: _openFilters,
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCar,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Pesquisar modelo...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFF1B1B1B),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                if (lotChip.isNotEmpty)
                  _activeChip(
                    'Lote: $lotChip',
                    onRemove: () => setState(() => _filters = _filters.copyWith(clearLot: true)),
                  ),
                if (catChip != null)
                  _activeChip(
                    'Categoria: ${categoryLabel(catChip)}',
                    onRemove: () => setState(() => _filters = _filters.copyWith(clearCategory: true)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          Expanded(
            child: ValueListenableBuilder<Box<CarModel>>(
              valueListenable: box.listenable(),
              builder: (_, b, __) {
                final cars = b.values.toList()
                  ..sort((a, c) => c.createdAt.compareTo(a.createdAt));

                final filtered = cars.where(_matches).toList();

                if (filtered.isEmpty) {
                  return const Center(
                    child: Text('Nenhum carro encontrado', style: TextStyle(color: Colors.white60)),
                  );
                }

                return ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (_, i) {
                    final car = filtered[i];
                    return InkWell(
                      onTap: () => _editCar(car),
                      onLongPress: () => _deleteCar(car),
                      child: CarCard(car: car),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _activeChip(String text, {required VoidCallback onRemove}) {
    return Chip(
      label: Text(text),
      deleteIcon: const Icon(Icons.close, size: 18),
      onDeleted: onRemove,
      backgroundColor: const Color(0xFF1B1B1B),
      labelStyle: const TextStyle(color: Colors.white70),
      deleteIconColor: Colors.white70,
      side: BorderSide.none,
    );
  }
}
