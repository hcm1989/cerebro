import 'package:hive/hive.dart';

enum NoteLinkKind { none, feeding, sleep }

class Note {
  const Note({
    required this.id,
    required this.text,
    required this.date,
    required this.at,
    this.linkedEntryId,
    this.linkedKind = NoteLinkKind.none,
    this.babyId = '',
  });

  final String id;
  final String text;
  final DateTime date;
  final DateTime at;
  final String? linkedEntryId;
  final NoteLinkKind linkedKind;
  final String babyId;

  Note copyWith({
    String? id,
    String? text,
    DateTime? date,
    DateTime? at,
    String? linkedEntryId,
    NoteLinkKind? linkedKind,
    String? babyId,
  }) {
    return Note(
      id: id ?? this.id,
      text: text ?? this.text,
      date: date ?? this.date,
      at: at ?? this.at,
      linkedEntryId: linkedEntryId ?? this.linkedEntryId,
      linkedKind: linkedKind ?? this.linkedKind,
      babyId: babyId ?? this.babyId,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Note &&
            id == other.id &&
            text == other.text &&
            date == other.date &&
            at == other.at &&
            linkedEntryId == other.linkedEntryId &&
            linkedKind == other.linkedKind &&
            babyId == other.babyId;
  }

  @override
  int get hashCode => Object.hash(
    id,
    text,
    date,
    at,
    linkedEntryId,
    linkedKind,
    babyId,
  );
}

class NoteAdapter extends TypeAdapter<Note> {
  @override
  final int typeId = 5;

  @override
  Note read(BinaryReader reader) {
    return Note(
      id: reader.readString(),
      text: reader.readString(),
      date: reader.read() as DateTime,
      at: reader.read() as DateTime,
      linkedEntryId: reader.read() as String?,
      linkedKind: NoteLinkKind.values[reader.readByte()],
      babyId: reader.availableBytes > 0 ? reader.readString() : '',
    );
  }

  @override
  void write(BinaryWriter writer, Note obj) {
    writer
      ..writeString(obj.id)
      ..writeString(obj.text)
      ..write(obj.date)
      ..write(obj.at)
      ..write(obj.linkedEntryId)
      ..writeByte(obj.linkedKind.index)
      ..writeString(obj.babyId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is NoteAdapter && typeId == other.typeId;
}
