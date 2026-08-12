import 'package:hive/hive.dart';

/// Jenis kategori: pemasukan atau pengeluaran.
enum TxType { income, expense }

/// Kategori keuangan (TxCategory).
class TxCategory {
  final String id;
  String name;
  TxType type;
  String icon; // nama ikon (dipetakan ke IconData di UI)
  int color; // ARGB
  bool countsAsDaily; // dihitung sebagai konsumsi harian ("cukup hari")
  int limit; // batas kategori (0 = nonaktif)

  TxCategory({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.countsAsDaily = false,
    this.limit = 0,
  });

  TxCategory copyWith({
    String? name,
    TxType? type,
    String? icon,
    int? color,
    bool? countsAsDaily,
    int? limit,
  }) =>
      TxCategory(
        id: id,
        name: name ?? this.name,
        type: type ?? this.type,
        icon: icon ?? this.icon,
        color: color ?? this.color,
        countsAsDaily: countsAsDaily ?? this.countsAsDaily,
        limit: limit ?? this.limit,
      );
}

/// Transaksi keuangan.
class Tx {
  final String id;
  String categoryId;
  int amount;
  DateTime date;
  String note;
  String by; // key akun (mis. 'azwar' | 'dewi')
  String? tripId; // bila terkait trip → dikecualikan dari kalkulasi keuangan

  Tx({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note = '',
    required this.by,
    this.tripId,
  });
}

/// Item Eisenhower Matrix (rencana belanja terklasifikasi kuadran).
/// quadrant: up (urgent&penting) | p (penting) | u (urgent) | n (nanti)
class MatrixItem {
  final String id;
  String title;
  int amount;
  String quadrant;
  int year;
  int month;
  bool done;
  String by;
  String? sourceType; // 'trip' | 'event' | 'maintenance' | null
  String? sourceId;

  MatrixItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.quadrant,
    required this.year,
    required this.month,
    this.done = false,
    required this.by,
    this.sourceType,
    this.sourceId,
  });
}

/// Target tabungan (Goal).
class Goal {
  final String id;
  String title;
  int target;
  int saved;
  DateTime? deadline;

  Goal({
    required this.id,
    required this.title,
    required this.target,
    required this.saved,
    this.deadline,
  });

  double get progress => target <= 0 ? 0 : (saved / target).clamp(0, 1);
}

// ================= Hive Adapters (manual, tanpa code-gen) =================

class TxCategoryAdapter extends TypeAdapter<TxCategory> {
  @override
  final int typeId = 1;
  @override
  TxCategory read(BinaryReader r) => TxCategory(
        id: r.readString(),
        name: r.readString(),
        type: TxType.values[r.readByte()],
        icon: r.readString(),
        color: r.readInt(),
        countsAsDaily: r.readBool(),
        limit: r.readInt(),
      );
  @override
  void write(BinaryWriter w, TxCategory o) {
    w.writeString(o.id);
    w.writeString(o.name);
    w.writeByte(o.type.index);
    w.writeString(o.icon);
    w.writeInt(o.color);
    w.writeBool(o.countsAsDaily);
    w.writeInt(o.limit);
  }
}

class TxAdapter extends TypeAdapter<Tx> {
  @override
  final int typeId = 2;
  @override
  Tx read(BinaryReader r) => Tx(
        id: r.readString(),
        categoryId: r.readString(),
        amount: r.readInt(),
        date: DateTime.fromMillisecondsSinceEpoch(r.readInt()),
        note: r.readString(),
        by: r.readString(),
        tripId: r.readBool() ? r.readString() : null,
      );
  @override
  void write(BinaryWriter w, Tx o) {
    w.writeString(o.id);
    w.writeString(o.categoryId);
    w.writeInt(o.amount);
    w.writeInt(o.date.millisecondsSinceEpoch);
    w.writeString(o.note);
    w.writeString(o.by);
    w.writeBool(o.tripId != null);
    if (o.tripId != null) w.writeString(o.tripId!);
  }
}

class MatrixItemAdapter extends TypeAdapter<MatrixItem> {
  @override
  final int typeId = 3;
  @override
  MatrixItem read(BinaryReader r) => MatrixItem(
        id: r.readString(),
        title: r.readString(),
        amount: r.readInt(),
        quadrant: r.readString(),
        year: r.readInt(),
        month: r.readInt(),
        done: r.readBool(),
        by: r.readString(),
        sourceType: r.readBool() ? r.readString() : null,
        sourceId: r.readBool() ? r.readString() : null,
      );
  @override
  void write(BinaryWriter w, MatrixItem o) {
    w.writeString(o.id);
    w.writeString(o.title);
    w.writeInt(o.amount);
    w.writeString(o.quadrant);
    w.writeInt(o.year);
    w.writeInt(o.month);
    w.writeBool(o.done);
    w.writeString(o.by);
    w.writeBool(o.sourceType != null);
    if (o.sourceType != null) w.writeString(o.sourceType!);
    w.writeBool(o.sourceId != null);
    if (o.sourceId != null) w.writeString(o.sourceId!);
  }
}

class GoalAdapter extends TypeAdapter<Goal> {
  @override
  final int typeId = 4;
  @override
  Goal read(BinaryReader r) => Goal(
        id: r.readString(),
        title: r.readString(),
        target: r.readInt(),
        saved: r.readInt(),
        deadline:
            r.readBool() ? DateTime.fromMillisecondsSinceEpoch(r.readInt()) : null,
      );
  @override
  void write(BinaryWriter w, Goal o) {
    w.writeString(o.id);
    w.writeString(o.title);
    w.writeInt(o.target);
    w.writeInt(o.saved);
    w.writeBool(o.deadline != null);
    if (o.deadline != null) w.writeInt(o.deadline!.millisecondsSinceEpoch);
  }
}
