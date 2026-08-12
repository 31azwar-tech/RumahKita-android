import 'package:hive/hive.dart';
import 'schedule.dart' show Hm;

/// Estimasi biaya per item pada satu segmen.
class EstItem {
  final String id;
  String categoryId;
  int amount;
  EstItem({required this.id, required this.categoryId, required this.amount});
}

/// Item persiapan (checklist) per segmen.
class PrepItem {
  final String id;
  String text;
  bool done;
  PrepItem({required this.id, required this.text, this.done = false});
}

/// Segmen perjalanan (satu aktivitas dalam satu trip).
class Segment {
  final String id;
  DateTime date;
  Hm? startTime;
  String mode; // 'until' | 'duration'
  Hm? endTime;
  int? durationMin;
  String location;
  String transport; // 'mobil' | 'pesawat' | 'jalan' | ...
  String activity;
  List<EstItem> estItems;
  List<PrepItem> prep;

  Segment({
    required this.id,
    required this.date,
    this.startTime,
    this.mode = 'until',
    this.endTime,
    this.durationMin,
    this.location = '',
    this.transport = 'mobil',
    this.activity = '',
    List<EstItem>? estItems,
    List<PrepItem>? prep,
  })  : estItems = estItems ?? [],
        prep = prep ?? [];
}

/// Perjalanan.
class Trip {
  final String id;
  String dest;
  String note;
  DateTime start;
  DateTime end;
  String by;
  String? matrixId;
  List<Segment> segments;

  Trip({
    required this.id,
    required this.dest,
    this.note = '',
    required this.start,
    required this.end,
    required this.by,
    this.matrixId,
    List<Segment>? segments,
  }) : segments = segments ?? [];
}

// ================= Hive Adapters =================

class _HmIo {
  static void write(BinaryWriter w, Hm? t) {
    w.writeBool(t != null);
    if (t != null) {
      w.writeByte(t.h);
      w.writeByte(t.m);
    }
  }

  static Hm? read(BinaryReader r) =>
      r.readBool() ? Hm(r.readByte(), r.readByte()) : null;
}

class EstItemAdapter extends TypeAdapter<EstItem> {
  @override
  final int typeId = 10;
  @override
  EstItem read(BinaryReader r) => EstItem(
        id: r.readString(),
        categoryId: r.readString(),
        amount: r.readInt(),
      );
  @override
  void write(BinaryWriter w, EstItem o) {
    w.writeString(o.id);
    w.writeString(o.categoryId);
    w.writeInt(o.amount);
  }
}

class PrepItemAdapter extends TypeAdapter<PrepItem> {
  @override
  final int typeId = 11;
  @override
  PrepItem read(BinaryReader r) => PrepItem(
        id: r.readString(),
        text: r.readString(),
        done: r.readBool(),
      );
  @override
  void write(BinaryWriter w, PrepItem o) {
    w.writeString(o.id);
    w.writeString(o.text);
    w.writeBool(o.done);
  }
}

class SegmentAdapter extends TypeAdapter<Segment> {
  @override
  final int typeId = 12;
  @override
  Segment read(BinaryReader r) {
    final id = r.readString();
    final date = DateTime.fromMillisecondsSinceEpoch(r.readInt());
    final startTime = _HmIo.read(r);
    final mode = r.readString();
    final endTime = _HmIo.read(r);
    final hasDur = r.readBool();
    final durationMin = hasDur ? r.readInt() : null;
    final location = r.readString();
    final transport = r.readString();
    final activity = r.readString();
    final est = <EstItem>[];
    final ne = r.readInt();
    for (var i = 0; i < ne; i++) {
      est.add(EstItem(
        id: r.readString(),
        categoryId: r.readString(),
        amount: r.readInt(),
      ));
    }
    final prep = <PrepItem>[];
    final np = r.readInt();
    for (var i = 0; i < np; i++) {
      prep.add(PrepItem(
        id: r.readString(),
        text: r.readString(),
        done: r.readBool(),
      ));
    }
    return Segment(
      id: id,
      date: date,
      startTime: startTime,
      mode: mode,
      endTime: endTime,
      durationMin: durationMin,
      location: location,
      transport: transport,
      activity: activity,
      estItems: est,
      prep: prep,
    );
  }

  @override
  void write(BinaryWriter w, Segment o) {
    w.writeString(o.id);
    w.writeInt(o.date.millisecondsSinceEpoch);
    _HmIo.write(w, o.startTime);
    w.writeString(o.mode);
    _HmIo.write(w, o.endTime);
    w.writeBool(o.durationMin != null);
    if (o.durationMin != null) w.writeInt(o.durationMin!);
    w.writeString(o.location);
    w.writeString(o.transport);
    w.writeString(o.activity);
    w.writeInt(o.estItems.length);
    for (final e in o.estItems) {
      w.writeString(e.id);
      w.writeString(e.categoryId);
      w.writeInt(e.amount);
    }
    w.writeInt(o.prep.length);
    for (final p in o.prep) {
      w.writeString(p.id);
      w.writeString(p.text);
      w.writeBool(p.done);
    }
  }
}

class TripAdapter extends TypeAdapter<Trip> {
  @override
  final int typeId = 13;
  final _seg = SegmentAdapter();
  @override
  Trip read(BinaryReader r) {
    final id = r.readString();
    final dest = r.readString();
    final note = r.readString();
    final start = DateTime.fromMillisecondsSinceEpoch(r.readInt());
    final end = DateTime.fromMillisecondsSinceEpoch(r.readInt());
    final by = r.readString();
    final matrixId = r.readBool() ? r.readString() : null;
    final n = r.readInt();
    final segs = <Segment>[];
    for (var i = 0; i < n; i++) {
      segs.add(_seg.read(r));
    }
    return Trip(
      id: id,
      dest: dest,
      note: note,
      start: start,
      end: end,
      by: by,
      matrixId: matrixId,
      segments: segs,
    );
  }

  @override
  void write(BinaryWriter w, Trip o) {
    w.writeString(o.id);
    w.writeString(o.dest);
    w.writeString(o.note);
    w.writeInt(o.start.millisecondsSinceEpoch);
    w.writeInt(o.end.millisecondsSinceEpoch);
    w.writeString(o.by);
    w.writeBool(o.matrixId != null);
    if (o.matrixId != null) w.writeString(o.matrixId!);
    w.writeInt(o.segments.length);
    for (final s in o.segments) {
      _seg.write(w, s);
    }
  }
}
