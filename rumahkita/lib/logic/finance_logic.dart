import '../models/finance.dart';
import '../models/schedule.dart';
import '../models/settings.dart';

/// Konstanta & util tanggal (mirror dari sumber JS).
const gajiCat = 'gaji';

const bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
];
const bulanSg = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
];

String periodKey(int y, int m) =>
    '$y-${m.toString().padLeft(2, '0')}';

DateTime _dOnly(DateTime d) => DateTime(d.year, d.month, d.day);

int daysBetween(DateTime a, DateTime b) =>
    _dOnly(b).difference(_dOnly(a)).inDays;

/// Rentang periode dengan start & end.
class PeriodRange {
  final DateTime start, end;
  const PeriodRange(this.start, this.end);
}

/// {y,m} label periode.
class YM {
  final int y, m;
  const YM(this.y, this.m);
}

/// Logika keuangan berbasis PERIODE GAJIAN.
/// Periode "bulan m/y" dimulai pada tanggal gaji di bulan sebelumnya,
/// berakhir sehari sebelum gaji bulan m/y. Prioritas:
/// override manual > deteksi transaksi gaji > paydayDefault.
class FinanceLogic {
  final List<Tx> transactions;
  final List<TxCategory> categories;
  final AppSettings settings;

  FinanceLogic({
    required this.transactions,
    required this.categories,
    required this.settings,
  });

  TxCategory? catById(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  bool isExpense(Tx t) => catById(t.categoryId)?.type == TxType.expense;
  bool isIncome(Tx t) => catById(t.categoryId)?.type == TxType.income;

  DateTime payDayInMonth(int y, int m) {
    final gaji = transactions.where((t) =>
        t.categoryId == gajiCat &&
        t.date.year == y &&
        t.date.month == m);
    if (gaji.isNotEmpty) {
      final min = gaji.reduce((a, t) => t.date.isBefore(a.date) ? t : a);
      return DateTime(min.date.year, min.date.month, min.date.day);
    }
    final def = settings.paydayDefault;
    final last = DateTime(y, m + 1, 0).day; // hari terakhir bulan m
    return DateTime(y, m, def < last ? def : last);
  }

  PeriodRange periodRange(int y, int m) {
    final ov = settings.periodOverrides[periodKey(y, m)];
    if (ov != null && ov['start'] != null && ov['end'] != null) {
      return PeriodRange(_parseDMY(ov['start']!), _parseDMY(ov['end']!));
    }
    final pm = m == 1 ? 12 : m - 1;
    final py = m == 1 ? y - 1 : y;
    final start = payDayInMonth(py, pm);
    final thisPay = payDayInMonth(y, m);
    final end = thisPay.subtract(const Duration(days: 1));
    return PeriodRange(start, end);
  }

  DateTime _parseDMY(String s) {
    final p = s.split('-').map(int.parse).toList();
    return DateTime(p[0], p[1], p[2]);
  }

  String periodLabel(int y, int m) {
    final r = periodRange(y, m);
    final sameY = r.start.year == r.end.year;
    final sPart =
        '${r.start.day} ${bulanSg[r.start.month - 1]}${sameY ? '' : ' ${r.start.year}'}';
    final ePart = '${r.end.day} ${bulanSg[r.end.month - 1]} ${r.end.year}';
    return '$sPart – $ePart';
  }

  /// Periode yang memuat tanggal tertentu.
  YM periodOf(DateTime date) {
    for (final off in [0, 1, -1]) {
      final base = DateTime(date.year, date.month + off, 1);
      final y = base.year, m = base.month;
      final r = periodRange(y, m);
      final dd = _dOnly(date);
      if (!dd.isBefore(r.start) && !dd.isAfter(r.end)) return YM(y, m);
    }
    return YM(date.year, date.month);
  }

  /// Transaksi dalam periode gajian bulan m/y (mengecualikan tripId).
  List<Tx> txInMonth(int y, int m) {
    final r = periodRange(y, m);
    return transactions.where((t) {
      if (t.tripId != null) return false;
      final d = _dOnly(t.date);
      return !d.isBefore(r.start) && !d.isAfter(r.end);
    }).toList();
  }

  int totalIncome(int y, int m) =>
      txInMonth(y, m).where(isIncome).fold(0, (a, t) => a + t.amount);

  int totalExpense(int y, int m) =>
      txInMonth(y, m).where(isExpense).fold(0, (a, t) => a + t.amount);

  int kumulatif() {
    int inc = 0, exp = 0;
    for (final t in transactions) {
      if (t.tripId != null) continue;
      if (isIncome(t)) inc += t.amount;
      if (isExpense(t)) exp += t.amount;
    }
    return inc - exp;
  }

  int expenseByCategory(String cid, int y, int m) => txInMonth(y, m)
      .where((t) => t.categoryId == cid)
      .fold(0, (a, t) => a + t.amount);

  /// Estimasi "cukup hari" — berapa hari sisa saldo akan bertahan.
  CukupHari cukupHari({
    required int year,
    required int month,
    required int budgetBelanja,
    required DateTime today,
    int? lajuManual,
  }) {
    final r = periodRange(year, month);
    final txb = txInMonth(year, month);
    int totalPeng = 0;
    for (final t in txb) {
      if (isExpense(t)) totalPeng += t.amount;
    }
    final sisa = budgetBelanja - totalPeng;
    final dailyCats = categories.where((c) => c.countsAsDaily).toList();
    final dailyIds = dailyCats.map((c) => c.id).toSet();
    int konsumsi = 0;
    for (final t in txb) {
      if (dailyIds.contains(t.categoryId)) konsumsi += t.amount;
    }
    final hari = (daysBetween(r.start, today) + 1).clamp(1, 1 << 30);
    final avg = konsumsi / hari;
    final laju = (lajuManual != null && lajuManual > 0) ? lajuManual.toDouble() : avg;
    int ch = laju > 0 ? (sisa / laju).floor() : 0;
    if (ch < 0) ch = 0;
    final habis = today.add(Duration(days: ch));
    return CukupHari(
      sisaSaldo: sisa,
      avgHarian: avg.round(),
      laju: laju.round(),
      cukupHari: ch,
      tanggalHabis: habis,
      dailyCategories: dailyCats,
    );
  }
}

class CukupHari {
  final int sisaSaldo, avgHarian, laju, cukupHari;
  final DateTime tanggalHabis;
  final List<TxCategory> dailyCategories;
  const CukupHari({
    required this.sisaSaldo,
    required this.avgHarian,
    required this.laju,
    required this.cukupHari,
    required this.tanggalHabis,
    required this.dailyCategories,
  });
}

int shiftPeriodMonths(int y, int m, int n) {
  final t = DateTime(y, m - 1 + n, 1);
  return t.year * 12 + (t.month - 1);
}

YM shiftPeriod(int y, int m, int n) {
  final t = DateTime(y, m + n - 1, 1);
  return YM(t.year, t.month);
}

// ---------------- Maintenance: jatuh tempo ----------------
DateTime addUnit(DateTime d, int n, String unit) {
  final y = d.year, m = d.month, day = d.day;
  switch (unit) {
    case 'hari':
      return DateTime(y, m, day + n);
    case 'minggu':
      return DateTime(y, m, day + n * 7);
    case 'bulan':
      return DateTime(y, m + n, day);
    default:
      return DateTime(y + n, m, day);
  }
}

DateTime? nextDue(Maintenance m) =>
    m.intervalN <= 0 ? null : addUnit(m.last, m.intervalN, m.intervalUnit);

class DueInfo {
  final String status; // manual|lewat|jatuhTempo|mendatang
  final DateTime? due;
  final int selisih;
  const DueInfo(this.status, this.due, this.selisih);
}

DueInfo dueInfo(Maintenance m, DateTime today) {
  final due = nextDue(m);
  if (due == null) return const DueInfo('manual', null, 99999);
  final s = daysBetween(today, due);
  if (s < 0) return DueInfo('lewat', due, s);
  if (s <= 7) return DueInfo('jatuhTempo', due, s);
  return DueInfo('mendatang', due, s);
}

const dueLabel = {
  'manual': 'Manual',
  'lewat': 'Lewat',
  'jatuhTempo': 'Jatuh tempo',
  'mendatang': 'Mendatang',
};

// ---------------- Pengingat (derived) ----------------
class Reminder {
  final String source; // 'acara' | 'maintenance'
  final String srcId;
  final String judul;
  final DateTime tanggal;
  final int selisih;
  final int nominal;
  final bool done;
  const Reminder(this.source, this.srcId, this.judul, this.tanggal,
      this.selisih, this.nominal, this.done);
}

List<Reminder> buildReminders(
  List<EventItem> events,
  List<Maintenance> maint,
  DateTime today, {
  int horizon = 7,
}) {
  final out = <Reminder>[];
  for (final e in events) {
    if (e.done) continue;
    final s = daysBetween(today, e.date);
    if (s >= 0 && s <= horizon) {
      out.add(Reminder('acara', e.id, e.title, e.date, s, e.biaya, e.done));
    }
  }
  for (final m in maint) {
    if (m.done) continue;
    final info = dueInfo(m, today);
    if (info.status == 'lewat' || info.status == 'jatuhTempo') {
      out.add(Reminder('maintenance', m.id, m.name, info.due!, info.selisih,
          m.biaya, m.done));
    }
  }
  out.sort((a, b) => a.selisih.compareTo(b.selisih));
  return out;
}

// ---------------- Dashboard feed (Hari ini / Minggu ini) ----------------
DateTime startOfWeek(DateTime d) {
  final x = DateTime(d.year, d.month, d.day);
  final dow = (x.weekday + 6) % 7; // Senin=0
  return x.subtract(Duration(days: dow));
}

DateTime endOfWeek(DateTime d) =>
    startOfWeek(d).add(const Duration(days: 6));

bool inRange(DateTime d, DateTime a, DateTime b) {
  final x = DateTime(d.year, d.month, d.day);
  return !x.isBefore(a) && !x.isAfter(b);
}
