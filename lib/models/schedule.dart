import 'package:hive/hive.dart';

/// Waktu jam:menit sederhana (nullable pada event tanpa jam).
class Hm {
  final int h, m;
  const Hm(this.h, this.m);
}

/// Aturan pengulangan event.
class Recur {
  bool aktif;
  int n;
  String unit; // 'hari' | 'minggu' | 'bulan' | 'tahun'
  DateTime? sampai;
  Recur({this.aktif = false, this.n = 1, this.unit = 'bulan', this.sampai});
}

/// Kategori jadwal.
class EventCat {
  final String id;
  String label;
  int color;
  EventCat({required this.id, required this.label, required this.color});
}

/// Event / acara terjadwal.
class EventItem {
  final String id;
  String title;
  DateTime date;
  Hm? time;
  String categoryId;
  String note;
  Recur recur;
  int biaya;
  bool done;
  String by;

  EventItem({
    required this.id,
    required this.title,
    required this.date,
    this.time,
    required this.categoryId,
    this.note = '',
    Recur? recur,
    this.biaya = 0,
    this.done = false,
    required this.by,
  }) : recur = recur ?? Recur();
}

/// Perawatan berkala (maintenance).
class Maintenance {
  final String id;
  String name;
  int intervalN;
  String intervalUnit; // 'hari' | 'minggu' | 'bulan' | 'tahun'
  DateTime last;
  int biaya;
  bool done;
  String by;

  Maintenance({
    required this.id,
    required this.name,
    required this.intervalN,
    required this.intervalUnit,
    required this.last,
    this.biaya = 0,
    this.done = false,
    required this.by,
  });
}

// ================= Hive Adapters =================

class EventCatAdapter extends TypeAdapter<EventCat> {
  @override
  final int typeId = 5;
  @override
  EventCat read(BinaryReader r) =>
      EventCat(id: r.readString(), label: r.readString(), color: r.readInt());
  @override
  void write(BinaryWriter w, EventCat o) {
    w.writeString(o.id);
    w.writeString(o.label);
    w.writeInt(o.color);
  }
}

class EventItemAdapter extends TypeAdapter<EventItem> {
  @override
  final int typeId = 6;
  @override
  EventItem read(BinaryReader r) {
    final id = r.readString();
    final title = r.readString();
    final date = DateTime.fromMillisecondsSinceEpoch(r.readInt());
    final hasTime = r.readBool();
    final time = hasTime ? Hm(r.readByte(), r.readByte()) : null;
    final categoryId = r.readString();
    final note = r.readString();
    final recur = Recur(
      aktif: r.readBool(),
      n: r.readInt(),
      unit: r.readString(),
      sampai: r.readBool()
          ? DateTime.fromMillisecondsSinceEpoch(r.readInt())
          : null,
    );
    final biaya = r.readInt();
    final done = r.readBool();
    final by = r.readString();
    return EventItem(
      id: id,
      title: title,
      date: date,
      time: time,
      categoryId: categoryId,
      note: note,
      recur: recur,
      biaya: biaya,
      done: done,
      by: by,
    );
  }

  @override
  void write(BinaryWriter w, EventItem o) {
    w.writeString(o.id);
    w.writeString(o.title);
    w.writeInt(o.date.millisecondsSinceEpoch);
    w.writeBool(o.time != null);
    if (o.time != null) {
      w.writeByte(o.time!.h);
      w.writeByte(o.time!.m);
    }
    w.writeString(o.categoryId);
    w.writeString(o.note);
    w.writeBool(o.recur.aktif);
    w.writeInt(o.recur.n);
    w.writeString(o.recur.unit);
    w.writeBool(o.recur.sampai != null);
    if (o.recur.sampai != null) {
      w.writeInt(o.recur.sampai!.millisecondsSinceEpoch);
    }
    w.writeInt(o.biaya);
    w.writeBool(o.done);
    w.writeString(o.by);
  }
}

class MaintenanceAdapter extends TypeAdapter<Maintenance> {
  @override
  final int typeId = 7;
  @override
  Maintenance read(BinaryReader r) => Maintenance(
        id: r.readString(),
        name: r.readString(),
        intervalN: r.readInt(),
        intervalUnit: r.readString(),
        last: DateTime.fromMillisecondsSinceEpoch(r.readInt()),
        biaya: r.readInt(),
        done: r.readBool(),
        by: r.readString(),
      );
  @override
  void write(BinaryWriter w, Maintenance o) {
    w.writeString(o.id);
    w.writeString(o.name);
    w.writeInt(o.intervalN);
    w.writeString(o.intervalUnit);
    w.writeInt(o.last.millisecondsSinceEpoch);
    w.writeInt(o.biaya);
    w.writeBool(o.done);
    w.writeString(o.by);
  }
}
