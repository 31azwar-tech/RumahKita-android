import '../models/finance.dart';
import '../models/travel.dart';

/// Estimasi total trip (jumlah seluruh estItem di semua segmen).
int tripEstTotal(Trip t) => t.segments
    .fold(0, (a, sg) => a + sg.estItems.fold(0, (b, e) => b + e.amount));

/// Estimasi satu segmen.
int segEst(Segment sg) => sg.estItems.fold(0, (a, e) => a + e.amount);

/// Transaksi realisasi trip (yang tripId-nya cocok).
List<Tx> tripActualTx(List<Tx> txs, Trip t) =>
    txs.where((x) => x.tripId == t.id).toList();

/// Aktual total trip.
int tripActualTotal(List<Tx> txs, Trip t) =>
    tripActualTx(txs, t).fold(0, (a, x) => a + x.amount);

int tripDurasiHari(DateTime a, DateTime b) => b.difference(a).inDays + 1;

/// Estimasi per kategori: {categoryId -> nominal}.
Map<String, int> estByCat(Trip t) {
  final m = <String, int>{};
  for (final sg in t.segments) {
    for (final e in sg.estItems) {
      m[e.categoryId] = (m[e.categoryId] ?? 0) + e.amount;
    }
  }
  return m;
}

/// Aktual per kategori dari transaksi bertanda trip.
Map<String, int> actByCat(List<Tx> txs, Trip t) {
  final m = <String, int>{};
  for (final x in tripActualTx(txs, t)) {
    m[x.categoryId] = (m[x.categoryId] ?? 0) + x.amount;
  }
  return m;
}

int _dkey(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

/// Trip yang rentang tanggalnya memuat tanggal [d] (inklusif).
/// Dipakai untuk auto-tag transaksi Travel (mirror tripForDate PWA).
Trip? tripForDate(List<Trip> trips, DateTime d) {
  final key = _dkey(d);
  for (final t in trips) {
    final ka = _dkey(t.start), kb = _dkey(t.end);
    if (key >= ka && key <= kb) return t;
  }
  return null;
}
