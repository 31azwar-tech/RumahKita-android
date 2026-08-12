import 'package:hive/hive.dart';

/// Catatan jurnal harian.
class JournalEntry {
  final String id;
  DateTime date;
  int mood; // indeks 0..5 (lihat MOODS di seed)
  String title;
  String body;
  String by;
  String gratitude;

  JournalEntry({
    required this.id,
    required this.date,
    required this.mood,
    required this.title,
    required this.body,
    required this.by,
    this.gratitude = '',
  });
}

/// Refleksi berpasangan (dua jawaban, bisa disembunyikan sampai keduanya isi).
class Reflection {
  final String id;
  DateTime date;
  String prompt;
  String aAzwar;
  String aDewi;
  bool revealed;

  Reflection({
    required this.id,
    required this.date,
    required this.prompt,
    this.aAzwar = '',
    this.aDewi = '',
    this.revealed = false,
  });
}

// ================= Hive Adapters =================

class JournalEntryAdapter extends TypeAdapter<JournalEntry> {
  @override
  final int typeId = 8;
  @override
  JournalEntry read(BinaryReader r) => JournalEntry(
        id: r.readString(),
        date: DateTime.fromMillisecondsSinceEpoch(r.readInt()),
        mood: r.readInt(),
        title: r.readString(),
        body: r.readString(),
        by: r.readString(),
        gratitude: r.readString(),
      );
  @override
  void write(BinaryWriter w, JournalEntry o) {
    w.writeString(o.id);
    w.writeInt(o.date.millisecondsSinceEpoch);
    w.writeInt(o.mood);
    w.writeString(o.title);
    w.writeString(o.body);
    w.writeString(o.by);
    w.writeString(o.gratitude);
  }
}

class ReflectionAdapter extends TypeAdapter<Reflection> {
  @override
  final int typeId = 9;
  @override
  Reflection read(BinaryReader r) => Reflection(
        id: r.readString(),
        date: DateTime.fromMillisecondsSinceEpoch(r.readInt()),
        prompt: r.readString(),
        aAzwar: r.readString(),
        aDewi: r.readString(),
        revealed: r.readBool(),
      );
  @override
  void write(BinaryWriter w, Reflection o) {
    w.writeString(o.id);
    w.writeInt(o.date.millisecondsSinceEpoch);
    w.writeString(o.prompt);
    w.writeString(o.aAzwar);
    w.writeString(o.aDewi);
    w.writeBool(o.revealed);
  }
}
