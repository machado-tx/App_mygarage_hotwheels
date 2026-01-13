import 'dart:io';
import 'package:image_cropper/image_cropper.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../models/car_model.dart';
import '../services/storage_service.dart';
import '../widgets/car_card.dart';

class AddCarScreen extends StatefulWidget {
  final CarModel? car; // null = criar | preenchido = editar

  const AddCarScreen({super.key, this.car});

  @override
  State<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends State<AddCarScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _mattelLotCtrl;

  final ImagePicker _picker = ImagePicker();

  CarLot _category = CarLot.normal;

  // imagens já salvas (edição)
  late List<String> _existingImagePaths;
  // novas imagens escolhidas
  final List<File> _newPickedImages = [];

  bool get isEditing => widget.car != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.car?.name ?? '');
    _mattelLotCtrl = TextEditingController(text: widget.car?.mattelLot ?? '');
    _category = widget.car?.lot ?? CarLot.normal;
    _existingImagePaths = List<String>.from(widget.car?.imagePaths ?? []);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mattelLotCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final x = await _picker.pickImage(source: source, imageQuality: 100);
    if (x == null) return;

    final cropped = await ImageCropper().cropImage(
      sourcePath: x.path,
      compressFormat: ImageCompressFormat.jpg,
      compressQuality: 92,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Ajustar imagem',
          toolbarColor: const Color(0xFF0E0E0E),
          statusBarColor: const Color(0xFF0E0E0E),
          activeControlsWidgetColor: const Color(0xFF7C4DFF), // roxo
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false, // ✅ LIVRE (como você pediu)
          hideBottomControls: false,
          showCropGrid: true,
          cropFrameStrokeWidth: 2,
          toolbarWidgetColor: Colors.white,
          backgroundColor: const Color(0xFF0E0E0E),


        ),
        IOSUiSettings(
          title: 'Ajustar imagem',
        ),
      ],
    );

    if (cropped == null) return;

    setState(() => _newPickedImages.add(File(cropped.path)));

  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final mattelLot = _mattelLotCtrl.text.trim().toUpperCase();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o nome do modelo.')),
      );
      return;
    }
    if (mattelLot.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe o lote Mattel (A, B, C...).')),
      );
      return;
    }

    // copia novas imagens para a pasta do app
    final finalPaths = List<String>.from(_existingImagePaths);
    for (final f in _newPickedImages) {
      final p = await StorageService.copyImageToAppDir(f);
      finalPaths.add(p);
    }

    final tags = <String>[mattelLot]; // ✅ Lote Mattel guardado aqui

    final CarModel result = isEditing
        ? widget.car!.copyWith(
      name: name,
      imagePaths: finalPaths,
      lot: _category,
      tags: tags,
    )
        : CarModel(
      id: const Uuid().v4(),
      name: name,
      imagePaths: finalPaths,
      lot: _category,
      tags: tags,
      createdAt: DateTime.now(),
    );

    if (!mounted) return;
    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0E0E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E0E0E),
        title: Text(isEditing ? 'Editar carro' : 'Adicionar carro'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Nome do modelo', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              hintText: 'Ex.: Mustang GTD',
              filled: true,
              fillColor: Color(0xFF1B1B1B),
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),

          const SizedBox(height: 16),
          const Text('Lote (Mattel)', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          TextField(
            controller: _mattelLotCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(
              hintText: 'Ex.: A, B, C...',
              filled: true,
              fillColor: Color(0xFF1B1B1B),
              border: OutlineInputBorder(borderSide: BorderSide.none),
            ),
          ),

          const SizedBox(height: 16),
          const Text('Categoria', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: CarLot.values.map((c) {
              return ChoiceChip(
                label: Text(categoryLabel(c)),
                selected: _category == c,
                onSelected: (_) => setState(() => _category = c),
              );
            }).toList(),
          ),

          const SizedBox(height: 16),
          const Text('Fotos', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo),
                  label: const Text('Galeria'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Câmera'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),
          if (_existingImagePaths.isNotEmpty || _newPickedImages.isNotEmpty)
            SizedBox(
              height: 92,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (int i = 0; i < _existingImagePaths.length; i++)
                    _thumbExisting(i, _existingImagePaths[i]),
                  for (int i = 0; i < _newPickedImages.length; i++)
                    _thumbNew(i, _newPickedImages[i]),
                ],
              ),
            ),

          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Widget _thumbExisting(int index, String path) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(path),
              width: 92,
              height: 92,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 92,
                height: 92,
                color: const Color(0xFF2A2A2A),
                child: const Icon(Icons.broken_image, color: Colors.white54),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              onTap: () => setState(() => _existingImagePaths.removeAt(index)),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Icon(Icons.close, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _thumbNew(int index, File file) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(file, width: 92, height: 92, fit: BoxFit.cover),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              onTap: () => setState(() => _newPickedImages.removeAt(index)),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Icon(Icons.close, size: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
