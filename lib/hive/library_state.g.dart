// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_state.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class LibraryStateAdapter extends TypeAdapter<LibraryState> {
  @override
  final int typeId = 10;

  @override
  LibraryState read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return LibraryState(
      orderedIds: (fields[0] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, LibraryState obj) {
    writer
      ..writeByte(1)
      ..writeByte(0)
      ..write(obj.orderedIds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LibraryStateAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
