import '../data/store.dart';
import '../logic/finance_logic.dart';
import '../logic/today.dart';
import '../models/finance.dart';
import '../models/schedule.dart';
import '../widgets/format.dart';

/// Jawaban asisten: teks + chip saran lanjutan.
class AiAnswer {
  final String text;
  final List<String> chips;
  const AiAnswer(this.text, this.chips);
}

/// Label periode gaya AI: "Agustus 2026".
String _aiLabel(int y, int m) => '${bulan[m - 1]} $y';

const _aiBulanIdx = <String, int>{
  'januari': 0, 'februari': 1, 'pebruari': 1, 'maret': 2, 'april': 3,
  'mei': 4, 'juni': 5, 'juli': 6, 'agustus': 7, 'agu': 7, 'september': 8,
  'sept': 8, 'oktober': 9, 'okt': 9, 'november': 10, 'nov': 10,
  'desember': 11, 'des': 11,
};

class _Per {
  final int y, m;
  final String key, label;
  const _Per(this.y, this.m, this.key, this.label);
}

_Per _mkPer(int y, int m) => _Per(y, m, periodKey(y, m), _aiLabel(y, m));

/// Terjemahkan frasa bebas → periode. null bila tak menyebut periode.
_Per? _resolvePeriod(FinanceLogic calc, String q) {
  final now = calc.periodOf(finToday());
  if (RegExp(r'bulan lalu|periode lalu|bulan kemarin|sebelumnya').hasMatch(q)) {
    final p = shiftPeriod(now.y, now.m, -1);
    return _mkPer(p.y, p.m);
  }
  if (RegExp(r'bulan ini|periode ini|sekarang|saat ini').hasMatch(q)) {
    return _mkPer(now.y, now.m);
  }
  for (final name in _aiBulanIdx.keys) {
    if (RegExp('\\b$name\\b').hasMatch(q)) {
      final mi = _aiBulanIdx[name]!; // 0-based
      final ym = RegExp('$name\\s*(20\\d{2})').firstMatch(q);
      int? year = ym != null ? int.tryParse(ym.group(1)!) : null;
      if (year == null) {
        final curKey = now.y * 100 + now.m;
        var cand = now.y;
        if ((cand * 100 + (mi + 1)) > curKey) cand = now.y - 1;
        year = cand;
      }
      return _mkPer(year, mi + 1);
    }
  }
  return null;
}

// ---- Fungsi terkomputasi (mirror aiGet* PWA) ----
class _KV {
  final String name;
  final int value;
  final int limit;
  final bool over;
  const _KV(this.name, this.value, {this.limit = 0, this.over = false});
}

List<_KV> _byKategori(FinanceLogic calc, AppState s, int y, int m) {
  final map = <String, int>{};
  for (final t in calc.txInMonth(y, m).where(calc.isExpense)) {
    final c = calc.catById(t.categoryId);
    final nm = c?.name ?? 'Lainnya';
    map[nm] = (map[nm] ?? 0) + t.amount;
  }
  final out = map.entries.map((e) => _KV(e.key, e.value)).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  return out;
}

class _Tagihan {
  final String judul, jenis;
  final int biaya;
  final DateTime due;
  const _Tagihan(this.judul, this.biaya, this.due, this.jenis);
}

List<_Tagihan> _tagihan(AppState s, _Per? per, FinanceLogic calc) {
  bool inP(DateTime d) {
    if (per == null) return true;
    final r = calc.periodRange(per.y, per.m);
    final dd = DateTime(d.year, d.month, d.day);
    return !dd.isBefore(r.start) && !dd.isAfter(r.end);
  }

  final items = <_Tagihan>[];
  for (final e in s.events) {
    if (e.biaya > 0 && inP(e.date)) {
      items.add(_Tagihan(e.title, e.biaya, e.date, 'acara'));
    }
  }
  for (final mt in s.maintenance) {
    final due = nextDue(mt) ?? mt.last;
    if (mt.biaya > 0 && inP(due)) {
      items.add(_Tagihan(mt.name, mt.biaya, due, 'perawatan'));
    }
  }
  items.sort((a, b) => b.biaya.compareTo(a.biaya));
  return items;
}

/// Router utama: pertanyaan bebas → jawaban terkomputasi.
AiAnswer aiRoute(String qRaw, AppState s) {
  final calc = s.calc;
  final q = qRaw.toLowerCase();
  bool has(List<String> w) => w.any((x) => q.contains(x));
  final per = _resolvePeriod(calc, q);
  final now = calc.periodOf(finToday());
  _Per curPer() => per ?? _mkPer(now.y, now.m);
  String labelOf() => per?.label ?? _aiLabel(now.y, now.m);

  // 1) HARI TANPA PENGELUARAN
  if (has([
    'tidak ada pengeluaran', 'tanpa pengeluaran', 'tidak ada transaksi',
    'tanpa transaksi', 'tanggal berapa saja', 'hari kosong', 'tidak belanja',
    'tidak jajan'
  ])) {
    final p = curPer();
    final r = calc.periodRange(p.y, p.m);
    final exp = calc.txInMonth(p.y, p.m).where(calc.isExpense);
    final ada = exp
        .map((t) => '${t.date.year}-${t.date.month}-${t.date.day}')
        .toSet();
    final today = finToday();
    final clampMs = r.end.millisecondsSinceEpoch <
            DateTime(today.year, today.month, today.day).millisecondsSinceEpoch
        ? r.end
        : DateTime(today.year, today.month, today.day);
    final stop = !clampMs.isBefore(r.start) ? clampMs : r.end;
    final kosong = <DateTime>[];
    var adaN = 0;
    var d = DateTime(r.start.year, r.start.month, r.start.day);
    var guard = 0;
    while (!d.isAfter(stop) && guard < 400) {
      final k = '${d.year}-${d.month}-${d.day}';
      if (ada.contains(k)) {
        adaN++;
      } else {
        kosong.add(d);
      }
      d = DateTime(d.year, d.month, d.day + 1);
      guard++;
    }
    final total = adaN + kosong.length;
    if (kosong.isEmpty) {
      return AiAnswer(
          'Di ${p.label}, tiap hari (s/d ${tanggal(stop)}) tercatat ada pengeluaran — tak ada hari kosong. 👍',
          ['Kategori terbesar ${p.label}', 'Pengeluaran terbesar']);
    }
    final listed =
        kosong.take(15).map((d) => '• ${tanggal(d)}').join('\n');
    final more =
        kosong.length > 15 ? '\n…dan ${kosong.length - 15} tanggal lagi.' : '';
    return AiAnswer(
        'Di ${p.label} ada ${kosong.length} hari tanpa pengeluaran (dari $total hari s/d ${tanggal(stop)}):\n$listed$more',
        ['Total pengeluaran ${p.label}', 'Kategori terbesar']);
  }

  // 2) TAGIHAN (bukan transaksi)
  if (has(['tagihan', 'jatuh tempo', 'kewajiban', 'harus bayar', 'bill'])) {
    final items = _tagihan(s, per, calc);
    if (items.isEmpty) {
      return AiAnswer(
          'Tak ada tagihan terjadwal${per != null ? ' di ${per.label}' : ''} (acara/perawatan berbiaya). 🌿',
          ['Pengeluaran terbesar', 'Cukup berapa hari?']);
    }
    if (has(['terbesar', 'paling besar', 'paling mahal', 'tertinggi'])) {
      final t = items.first;
      return AiAnswer(
          'Tagihan terbesar${per != null ? ' di ${per.label}' : ''}: ${t.judul} — ${rupiah(t.biaya)} (${t.jenis}, ${tanggal(t.due)}).',
          ['Semua tagihan', 'Pengeluaran terbesar']);
    }
    final list = items
        .take(6)
        .map((t) => '• ${t.judul}: ${rupiah(t.biaya)} — ${t.jenis}, ${tanggal(t.due)}')
        .join('\n');
    return AiAnswer(
        'Tagihan terjadwal${per != null ? ' ${per.label}' : ''}:\n$list',
        ['Tagihan terbesar', 'Pengeluaran terbesar']);
  }

  // 3) PENGELUARAN TERBESAR (transaksi)
  if (has(['pengeluaran terbesar', 'transaksi terbesar', 'belanja terbesar', 'paling boros', 'pengeluaran paling']) ||
      (has(['terbesar', 'paling besar', 'paling mahal']) &&
          has(['pengeluaran', 'belanja', 'keluar', 'transaksi']))) {
    final p = curPer();
    final tx = calc.txInMonth(p.y, p.m).where(calc.isExpense).toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    if (tx.isEmpty) {
      return AiAnswer('Belum ada pengeluaran tercatat di ${p.label}.',
          ['Kategori terbesar', 'Ada tagihan?']);
    }
    final top = tx.take(5).toList().asMap().entries.map((e) {
      final t = e.value;
      final cat = calc.catById(t.categoryId)?.name ?? '';
      final note = t.note.isEmpty ? '(tanpa catatan)' : t.note;
      return '${e.key + 1}. $note — ${rupiah(t.amount)} ($cat, ${tanggal(t.date)})';
    }).join('\n');
    return AiAnswer('Pengeluaran terbesar ${p.label}:\n$top',
        ['Kategori terbesar', 'Total pengeluaran ${p.label}']);
  }

  // 4) KATEGORI TERBESAR
  if ((has(['kategori']) &&
          has(['terbesar', 'paling banyak', 'boros', 'habis di mana', 'kemana', 'ke mana'])) ||
      has(['kategori terbesar'])) {
    final p = curPer();
    final items = <_KV>[];
    for (final c in s.categories.where((c) => c.type == TxType.expense)) {
      final v = calc.expenseByCategory(c.id, p.y, p.m);
      if (v > 0) {
        items.add(_KV(c.name, v,
            limit: c.limit, over: c.limit > 0 && v > c.limit));
      }
    }
    items.sort((a, b) => b.value.compareTo(a.value));
    if (items.isEmpty) {
      return AiAnswer('Belum ada pengeluaran tercatat di ${p.label}.',
          ['Ada tagihan?', 'Saldo saya']);
    }
    final top = items.take(5).toList().asMap().entries.map((e) {
      final c = e.value;
      final lim = c.limit > 0
          ? ' (batas ${rupiah(c.limit)}${c.over ? ' ⚠️ lewat' : ''})'
          : '';
      return '${e.key + 1}. ${c.name}: ${rupiah(c.value)}$lim';
    }).join('\n');
    return AiAnswer('Kategori pengeluaran terbesar ${p.label}:\n$top',
        ['Pengeluaran terbesar', 'Saran hemat']);
  }

  // 5) TOTAL PENGELUARAN / RINGKAS PERIODE
  if (has(['total pengeluaran', 'berapa pengeluaran', 'pengeluaran', 'habis berapa', 'belanja berapa'])) {
    final p = curPer();
    final txb = calc.txInMonth(p.y, p.m).where(calc.isExpense).toList();
    final total = txb.fold(0, (a, t) => a + t.amount);
    if (txb.isEmpty) {
      return AiAnswer('Belum ada pengeluaran tercatat di ${p.label}.',
          ['Ada tagihan?', 'Saldo saya']);
    }
    final brk = _byKategori(calc, s, p.y, p.m)
        .take(4)
        .map((c) => '  – ${c.name}: ${rupiah(c.value)}')
        .join('\n');
    return AiAnswer(
        'Total pengeluaran ${p.label}: ${rupiah(total)} (${txb.length} transaksi)\n$brk',
        ['Kategori terbesar', 'Pengeluaran terbesar']);
  }

  // 6) SALDO / RINGKASAN
  if (has(['saldo', 'ringkas', 'kondisi', 'keuangan', 'pemasukan', 'masuk berapa', 'sisa uang'])) {
    final p = curPer();
    final masuk = calc.totalIncome(p.y, p.m);
    final keluar = calc.totalExpense(p.y, p.m);
    final kum = calc.kumulatif();
    return AiAnswer(
        'Ringkasan ${p.label}:\n• Pemasukan: ${rupiah(masuk)}\n• Pengeluaran: ${rupiah(keluar)}\n• Saldo: ${rupiah(masuk - keluar)}\n• Kumulatif semua waktu: ${kum >= 0 ? '+' : ''}${rupiah(kum)}',
        ['Kategori terbesar', 'Cukup berapa hari?', 'Ada tagihan?']);
  }

  // 7) CUKUP BERAPA HARI
  if (has(['cukup', 'berapa hari', 'bertahan', 'habis kapan', 'sampai kapan'])) {
    final p = curPer();
    final budget = s.monthlyBudget[periodKey(p.y, p.m)] ?? 4000000;
    final r = calc.cukupHari(
        year: p.y, month: p.m, budgetBelanja: budget, today: finToday());
    return AiAnswer(
        'Dengan pola belanja saat ini (${p.label}), dana cukup ~${r.cukupHari} hari lagi (sekitar ${tanggal(r.tanggalHabis)}). Rata-rata harian ${rupiah(r.avgHarian)}, sisa dana belanja ${rupiah(r.sisaSaldo)}.',
        ['Kategori terbesar', 'Saran hemat']);
  }

  // 8) GOAL
  if (has(['goal', 'nabung', 'menabung', 'tabungan', 'target'])) {
    if (s.goals.isEmpty) {
      return AiAnswer('Belum ada goal menabung. Buka menu Goal untuk membuatnya.',
          ['Saldo saya', 'Cukup berapa hari?']);
    }
    final list = s.goals.map((g) {
      final pct = g.target > 0 ? (g.saved / g.target * 100).round() : 0;
      return '• ${g.title}: ${rupiah(g.saved)} / ${rupiah(g.target)} ($pct%)';
    }).join('\n');
    return AiAnswer('Progress goal menabung:\n$list',
        ['Saldo saya', 'Saran hemat']);
  }

  // 9) SARAN HEMAT
  if (has(['hemat', 'saran', 'tips', 'kurangi', 'irit'])) {
    final p = curPer();
    final items = <_KV>[];
    for (final c in s.categories.where((c) => c.type == TxType.expense)) {
      final v = calc.expenseByCategory(c.id, p.y, p.m);
      if (v > 0) items.add(_KV(c.name, v));
    }
    items.sort((a, b) => b.value.compareTo(a.value));
    final top = items.isNotEmpty ? items.first : null;
    return AiAnswer(
        'Beberapa saran:\n• Fokus kategori terbesar${top != null ? ' — "${top.name}" (${rupiah(top.value)}) di ${p.label}' : ''}.\n• Sisihkan untuk goal di awal periode, bukan dari sisa.\n• Tunda item kuadran "Nanti Saja" di Matrix bila arus kas ketat.\n• Pantau "Cukup ~X hari" di Beranda.',
        ['Kategori terbesar', 'Goal saya']);
  }

  // 10) SAPAAN
  if (has(['halo', 'hai', 'hi ', 'pagi', 'siang', 'sore', 'malam', 'makasih', 'terima kasih'])) {
    return const AiAnswer(
        'Halo! Aku asisten RumahKita. Aku bisa membaca & menghitung datamu — coba tanya bebas, misalnya "Juni, tanggal berapa saja tak ada pengeluaran?" atau "tagihan terbesar bulan lalu".',
        ['Saldo saya', 'Cukup berapa hari?', 'Ada tagihan?', 'Goal saya']);
  }

  // FALLBACK
  return const AiAnswer(
      'Aku belum menangkap maksudnya. Aku bisa menghitung: saldo & ringkasan periode, total & kategori pengeluaran, pengeluaran terbesar, hari tanpa pengeluaran, tagihan terjadwal, "cukup berapa hari", dan goal menabung. Sebut juga periodenya (mis. "Juni") bila perlu.',
      ['Saldo saya', 'Kategori terbesar', 'Ada tagihan?', 'Goal saya']);
}
