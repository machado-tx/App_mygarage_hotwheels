import 'package:hive/hive.dart';

part 'car_model.g.dart';

/// ✅ Isso é CATEGORIA (Normal / T-Hunter / SuperTH)
@HiveType(typeId: 1)
enum CarLot {
  @HiveField(0)
  normal,
  @HiveField(1)
  thunter,
  @HiveField(2)
  superth,
}

/// ✅ tags agora vamos usar como: [ "A" ] (Lote Mattel)
@HiveType(typeId: 2)
class CarModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<String> imagePaths;

  /// ✅ Categoria
  @HiveField(3)
  final CarLot lot;

  /// ✅ Lote Mattel (A/B/C...) armazenado em tags[0]
  @HiveField(4)
  final List<String> tags;

  @HiveField(5)
  final DateTime createdAt;

  CarModel({
    required this.id,
    required this.name,
    required this.imagePaths,
    required this.lot,
    required this.tags,
    required this.createdAt,
  });

  /// Conveniência: pega o Lote Mattel salvo
  String get mattelLot => tags.isNotEmpty ? tags.first : '';

  CarModel copyWith({
    String? name,
    List<String>? imagePaths,
    CarLot? lot,
    List<String>? tags,
  }) {
    return CarModel(
      id: id,
      name: name ?? this.name,
      imagePaths: imagePaths ?? this.imagePaths,
      lot: lot ?? this.lot,
      tags: tags ?? this.tags,
      createdAt: createdAt,
    );
  }
}
