// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'car_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CarModelAdapter extends TypeAdapter<CarModel> {
  @override
  final int typeId = 2;

  @override
  CarModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CarModel(
      id: fields[0] as String,
      name: fields[1] as String,
      imagePaths: (fields[2] as List).cast<String>(),
      lot: fields[3] as CarLot,
      tags: (fields[4] as List).cast<String>(),
      createdAt: fields[5] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, CarModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.imagePaths)
      ..writeByte(3)
      ..write(obj.lot)
      ..writeByte(4)
      ..write(obj.tags)
      ..writeByte(5)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CarModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CarLotAdapter extends TypeAdapter<CarLot> {
  @override
  final int typeId = 1;

  @override
  CarLot read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CarLot.normal;
      case 1:
        return CarLot.thunter;
      case 2:
        return CarLot.superth;
      default:
        return CarLot.normal;
    }
  }

  @override
  void write(BinaryWriter writer, CarLot obj) {
    switch (obj) {
      case CarLot.normal:
        writer.writeByte(0);
        break;
      case CarLot.thunter:
        writer.writeByte(1);
        break;
      case CarLot.superth:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CarLotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
