import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/today.dart';
import '../logic/trip_calc.dart' as tc;
import '../logic/exporter.dart';
import '../models/finance.dart';
import '../models/schedule.dart' show Hm;
import '../models/travel.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/icons.dart';
import '../widgets/pickers.dart';
import '../sheets/tx_sheet.dart';
import 'goals.dart' show OverlayHeader;
import 'home.dart' show EmptyTab;

// ---- helpers estimasi/aktual ----
int tripEst(Trip t) =>
    t.segments.fold(0, (a, sg) => a + sg.estItems.fold(0, (b, e) => b + e.amount));

int tripActual(List<Tx> txs, Trip t) =>
    txs.where((x) => x.tripId == t.id).fold(0, (a, x) => a + x.amount);

int tripDurasi(DateTime a, DateTime b) => b.difference(a).inDays + 1;

class TripScreen extends ConsumerStatefulWidget {
  const TripScreen({super.key});
  @override
  ConsumerState<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends ConsumerState<TripScreen> {
  String? _openId;

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    if (_openId != null) {
      final trip = s.trips.where((t) => t.id == _openId).firstOrNull;
      if (trip != null) {
        return _TripDetail(trip: trip, onBack: () => setState(() => _openId = null));
      }
    }
    final trips = [...s.trips]..sort((a, b) => a.start.compareTo(b.start));
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            OverlayHeader(
              title: 'Traveling',
              action: RkButton(
                label: 'Trip',
                icon: Icons.add,
                color: RkColors.clay,
                onTap: () => showRkSheet(context, const TripSheet()),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
                children: [
                  if (trips.isEmpty)
                    const EmptyTab(
                      title: 'Belum ada rencana perjalanan',
                      body:
                          'Tekan "+ Trip" untuk membuat perjalanan pertamamu.',
                    ),
                  for (final t in trips)
                    _TripListCard(
                      trip: t,
                      actual: tripActual(s.transactions, t),
                      onOpen: () => setState(() => _openId = t.id),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TripListCard extends StatelessWidget {
  final Trip trip;
  final int actual;
  final VoidCallback onOpen;
  const _TripListCard(
      {required this.trip, required this.actual, required this.onOpen});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final est = tripEst(trip);
    final over = actual > est && est > 0;
    final future = trip.start.isAfter(todayDateOnly());
    final totalPrep =
        trip.segments.fold(0, (a, sg) => a + sg.prep.length);
    final donePrep = trip.segments
        .fold(0, (a, sg) => a + sg.prep.where((x) => x.done).length);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RkCard(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: RkColors.clay.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.location_on_outlined,
                      size: 20, color: RkColors.clay),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.dest,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: p.ink)),
                      Text(
                          '${tanggal(trip.start)} – ${tanggal(trip.end)} · ${tripDurasi(trip.start, trip.end)} hari',
                          style:
                              TextStyle(fontSize: 12, color: p.inkSoft)),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: p.inkSoft),
              ],
            ),
            if (trip.segments.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  _TMini(label: 'ESTIMASI', value: rupiah(est)),
                  _TMini(
                      label: 'AKTUAL',
                      value: rupiah(actual),
                      color: over ? RkColors.expense : RkColors.income),
                  _TMini(
                      label: 'BAWAAN',
                      value: '$donePrep/$totalPrep',
                      alignEnd: true),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  RkChip(
                    label: future ? 'Akan datang' : 'Berlangsung/lalu',
                    color: future ? RkColors.teal : RkColors.goldDark,
                  ),
                  const SizedBox(width: 6),
                  if (over)
                    RkChip(label: 'Over budget', color: RkColors.expense)
                  else if (est > 0)
                    RkChip(
                        label: 'Sesuai/di bawah', color: RkColors.income),
                ],
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text('Belum ada agenda — ketuk untuk menyusun →',
                    style: TextStyle(
                        fontSize: 12,
                        color: RkColors.clay,
                        fontWeight: FontWeight.w600)),
              ),
          ],
        ),
      ),
    );
  }
}

class _TMini extends StatelessWidget {
  final String label, value;
  final Color? color;
  final bool alignEnd;
  const _TMini(
      {required this.label,
      required this.value,
      this.color,
      this.alignEnd = false});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Expanded(
      flex: alignEnd ? 0 : 1,
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: p.inkSoft)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: color ?? p.ink)),
        ],
      ),
    );
  }
}

// ---- Detail ----
class _TripDetail extends ConsumerStatefulWidget {
  final Trip trip;
  final VoidCallback onBack;
  const _TripDetail({required this.trip, required this.onBack});
  @override
  ConsumerState<_TripDetail> createState() => _TripDetailState();
}

class _TripDetailState extends ConsumerState<_TripDetail> {
  int _tab = 1; // 0 Persiapan, 1 Rencana

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final t = s.trips.where((x) => x.id == widget.trip.id).firstOrNull ??
        widget.trip;
    final est = tripEst(t);
    final actual = tripActual(s.transactions, t);
    final over = actual > est && est > 0;
    final selisih = (est - actual).abs();

    final eb = tc.estByCat(t);
    final ab = tc.actByCat(s.transactions, t);
    final catIds = {...eb.keys, ...ab.keys}.toList();
    final tripTxs = s.transactions.where((x) => x.tripId == t.id).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 14, 4),
              child: Row(
                children: [
                  IconButton(
                      icon: const Icon(Icons.chevron_left,
                          color: RkColors.teal),
                      onPressed: widget.onBack),
                  Expanded(
                    child: Text(t.dest,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            color: p.ink)),
                  ),
                  GestureDetector(
                    onTap: () => showRkSheet(
                        context, _TripExportSheet(trip: t, tab: _tab)),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 11, vertical: 7),
                      decoration: BoxDecoration(
                        color: RkColors.teal.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.trending_up,
                              size: 15, color: RkColors.teal),
                          SizedBox(width: 5),
                          Text('Ekspor',
                              style: TextStyle(
                                  color: RkColors.teal,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: p.ink),
                    onPressed: () => showRkSheet(context, TripSheet(edit: t)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 40),
                children: [
                  Text(
                      '${tanggal(t.start)} – ${tanggal(t.end)} · ${tripDurasi(t.start, t.end)} hari',
                      style: TextStyle(fontSize: 12, color: p.inkSoft)),
                  const SizedBox(height: 12),
                  // ringkasan
                  RkCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _TSum(label: 'Estimasi', value: rupiah(est)),
                            Container(width: 1, height: 34, color: p.line),
                            _TSum(
                                label: 'Aktual',
                                value: rupiah(actual),
                                color: over
                                    ? RkColors.expense
                                    : RkColors.income),
                            Container(width: 1, height: 34, color: p.line),
                            _TSum(
                                label: over ? 'Over' : 'Sisa',
                                value: rupiah(selisih),
                                color: over
                                    ? RkColors.expense
                                    : RkColors.teal),
                          ],
                        ),
                        if (est > 0) ...[
                          const SizedBox(height: 12),
                          RkProgress(
                            value: (actual / est).clamp(0.0, 1.0),
                            color:
                                over ? RkColors.expense : RkColors.income,
                            height: 8,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text('${(actual / est * 100).round()}% terpakai',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: p.inkSoft)),
                              Text(over ? '⚠ Over budget' : '✓ Aman',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: over
                                          ? RkColors.expense
                                          : RkColors.income)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  // per kategori
                  if (catIds.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    RkCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Per kategori',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5,
                                      color: p.ink)),
                              Text('aktual / estimasi',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: p.inkSoft)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          for (final cid in catIds)
                            _CatRollup(
                              cat: s.calc.catById(cid),
                              est: eb[cid] ?? 0,
                              act: ab[cid] ?? 0,
                            ),
                        ],
                      ),
                    ),
                  ],
                  // riwayat transaksi
                  const SizedBox(height: 12),
                  RkCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Riwayat transaksi',
                                style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.5,
                                    color: p.ink)),
                            Text(
                                tripTxs.isEmpty
                                    ? '0 transaksi'
                                    : '${tripTxs.length} transaksi · ${rupiah(actual)}',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: p.inkSoft)),
                          ],
                        ),
                        if (tripTxs.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                                'Belum ada. Catat lewat tombol di bawah. Transaksi Travel tak menambah anggaran bulanan, tapi tetap tercatat di sini dan tampil di Anggaran.',
                                style: TextStyle(
                                    fontSize: 13,
                                    height: 1.5,
                                    color: p.inkSoft)),
                          )
                        else
                          for (final tx in tripTxs)
                            _TripTxRow(
                              tx: tx,
                              cat: s.calc.catById(tx.categoryId),
                              onTap: () => showRkSheet(
                                  context, TxSheet(edit: tx)),
                            ),
                      ],
                    ),
                  ),
                  // banner integrasi
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: RkColors.teal.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.repeat,
                            size: 16, color: RkColors.teal),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.5,
                                  color: RkColors.teal),
                              children: const [
                                TextSpan(text: 'Estimasi → '),
                                TextSpan(
                                    text: 'Matrix',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800)),
                                TextSpan(text: ' · agenda → '),
                                TextSpan(
                                    text: 'Kalender',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800)),
                                TextSpan(text: ' · aktual ← transaksi '),
                                TextSpan(
                                    text: 'Anggaran',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800)),
                                TextSpan(text: ' bertanda Travel.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // catat pengeluaran trip
                  const SizedBox(height: 12),
                  RkButton(
                    label: 'Catat pengeluaran trip ini',
                    icon: Icons.add,
                    color: RkColors.clay,
                    fullWidth: true,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    onTap: () =>
                        showRkSheet(context, TxSheet(presetTrip: t.id)),
                  ),
                  // tab Persiapan / Rencana
                  const SizedBox(height: 14),
                  RkSegmented<int>(
                    options: const [(0, 'Persiapan'), (1, 'Rencana')],
                    value: _tab,
                    onChanged: (v) => setState(() => _tab = v),
                  ),
                  const SizedBox(height: 14),
                  if (_tab == 0)
                    _PrepView(trip: t)
                  else
                    _PlanView(trip: t),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rencana (itinerary per hari) + tombol tambah agenda.
class _PlanView extends ConsumerWidget {
  final Trip trip;
  const _PlanView({required this.trip});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final t = s.trips.where((x) => x.id == trip.id).firstOrNull ?? trip;
    if (t.segments.isEmpty) {
      return Column(
        children: [
          const EmptyTab(
            title: 'Susun agenda perjalanan',
            body:
                'Tambahkan detail: tanggal, jam, lokasi, transport, aktivitas, bawaan, dan estimasi per kategori.',
          ),
          RkButton(
            label: 'Tambah Agenda',
            icon: Icons.add,
            color: RkColors.clay,
            fullWidth: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            onTap: () => showRkSheet(context, SegmentSheet(tripId: t.id)),
          ),
        ],
      );
    }
    final byDay = <String, List<Segment>>{};
    for (final sg in t.segments) {
      final k = '${sg.date.year}-${sg.date.month}-${sg.date.day}';
      (byDay[k] ??= []).add(sg);
    }
    final days = byDay.keys.toList()
      ..sort((a, b) => byDay[a]!.first.date.compareTo(byDay[b]!.first.date));
    final txs = s.transactions.where((x) => x.tripId == t.id).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < days.length; i++) ...[
          Builder(builder: (_) {
            final list = [...byDay[days[i]]!]
              ..sort((a, b) => (a.startTime?.h ?? 0) * 60 +
                  (a.startTime?.m ?? 0) -
                  ((b.startTime?.h ?? 0) * 60 + (b.startTime?.m ?? 0)));
            final d = list.first.date;
            final estDay =
                list.fold(0, (a, sg) => a + tc.segEst(sg));
            final actDay = txs
                .where((x) =>
                    x.date.year == d.year &&
                    x.date.month == d.month &&
                    x.date.day == d.day)
                .fold(0, (a, x) => a + x.amount);
            final over = actDay > estDay && estDay > 0;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 2, 2, 9),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 26,
                            height: 26,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: RkColors.teal,
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Text('${i + 1}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13)),
                          ),
                          const SizedBox(width: 8),
                          Text(tanggal(d),
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                  color: p.ink)),
                        ],
                      ),
                      Text('${rupiah(actDay)} / ${rupiah(estDay)}',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: over ? RkColors.expense : p.inkSoft)),
                    ],
                  ),
                ),
                for (final sg in list) _SegmentCard(trip: t, seg: sg),
                const SizedBox(height: 8),
              ],
            );
          }),
        ],
        OutlinedButton.icon(
          onPressed: () => showRkSheet(context, SegmentSheet(tripId: t.id)),
          icon: const Icon(Icons.add, size: 18, color: RkColors.clay),
          label: const Text('Tambah Agenda',
              style: TextStyle(
                  color: RkColors.clay, fontWeight: FontWeight.w700)),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 13),
            side: BorderSide(
                color: RkColors.clay.withOpacity(0.5),
                style: BorderStyle.solid),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(RkRadius.sm)),
          ),
        ),
      ],
    );
  }
}

/// Persiapan (checklist gabungan seluruh agenda).
class _PrepView extends ConsumerWidget {
  final Trip trip;
  const _PrepView({required this.trip});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final t = s.trips.where((x) => x.id == trip.id).firstOrNull ?? trip;
    if (t.segments.isEmpty) {
      return const EmptyTab(
        title: 'Belum ada barang bawaan',
        body:
            'Tambahkan agenda di tab Rencana — daftar bawaannya muncul otomatis di sini.',
      );
    }
    final all = t.segments.fold(0, (a, sg) => a + sg.prep.length);
    final done = t.segments
        .fold(0, (a, sg) => a + sg.prep.where((x) => x.done).length);
    final pct = all > 0 ? done / all : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RkCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total bawaan',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                          color: p.ink)),
                  Text(pct >= 1 ? 'Siap! 🎒' : '$done/$all',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color:
                              pct >= 1 ? RkColors.income : RkColors.clay)),
                ],
              ),
              const SizedBox(height: 8),
              RkProgress(
                  value: pct,
                  color: pct >= 1 ? RkColors.income : RkColors.clay,
                  height: 8),
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final sg in t.segments) _PrepGroup(trip: t, seg: sg),
      ],
    );
  }
}

class _PrepGroup extends ConsumerStatefulWidget {
  final Trip trip;
  final Segment seg;
  const _PrepGroup({required this.trip, required this.seg});
  @override
  ConsumerState<_PrepGroup> createState() => _PrepGroupState();
}

class _PrepGroupState extends ConsumerState<_PrepGroup> {
  final _txt = TextEditingController();
  @override
  void dispose() {
    _txt.dispose();
    super.dispose();
  }

  void _persist() => ref.read(storeProvider.notifier).updateTrip(widget.trip);

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final sg = widget.seg;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RkCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(transportIcon(sg.transport),
                    size: 18, color: RkColors.clay),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(sg.activity.isEmpty ? 'Agenda' : sg.activity,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: p.ink)),
                      Text(tanggalHari(sg.date),
                          style:
                              TextStyle(fontSize: 12, color: p.inkSoft)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (sg.prep.isEmpty)
              Text('Belum ada barang.',
                  style: TextStyle(fontSize: 13, color: p.inkSoft))
            else
              for (final pr in sg.prep)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      RkCheck(
                        on: pr.done,
                        size: 20,
                        onChanged: (_) {
                          setState(() => pr.done = !pr.done);
                          _persist();
                        },
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(pr.text,
                            style: TextStyle(
                                fontSize: 14,
                                color: pr.done ? p.inkSoft : p.ink,
                                decoration: pr.done
                                    ? TextDecoration.lineThrough
                                    : null)),
                      ),
                      GestureDetector(
                        onTap: () {
                          setState(() => sg.prep.remove(pr));
                          _persist();
                        },
                        child: Icon(Icons.close,
                            size: 15, color: p.inkSoft),
                      ),
                    ],
                  ),
                ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                    child: RkField(
                        controller: _txt, hint: 'Tambah barang…')),
                const SizedBox(width: 8),
                RkButton(
                  label: 'Tambah',
                  color: RkColors.clay,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 11),
                  onTap: () {
                    final v = _txt.text.trim();
                    if (v.isEmpty) return;
                    setState(() {
                      sg.prep.add(PrepItem(id: newId('i'), text: v));
                      _txt.clear();
                    });
                    _persist();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CatRollup extends StatelessWidget {
  final TxCategory? cat;
  final int est, act;
  const _CatRollup({required this.cat, required this.est, required this.act});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final col = cat != null ? Color(cat!.color) : p.inkSoft;
    final unplanned = est == 0 && act > 0;
    final over = act > est && est > 0;
    final pct = est > 0 ? (act / est).clamp(0.0, 1.0) : (act > 0 ? 1.0 : 0.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: col, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(cat?.name ?? 'Lainnya',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13.5,
                              color: p.ink)),
                    ),
                    if (unplanned || over) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 1),
                        decoration: BoxDecoration(
                          color: (unplanned ? RkColors.clay : RkColors.expense)
                              .withOpacity(0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(unplanned ? 'tak dianggarkan' : 'over',
                            style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: unplanned
                                    ? RkColors.clay
                                    : RkColors.expense)),
                      ),
                    ],
                  ],
                ),
              ),
              RichText(
                text: TextSpan(children: [
                  TextSpan(
                      text: rupiah(act),
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: (over || unplanned)
                              ? RkColors.expense
                              : RkColors.income)),
                  TextSpan(
                      text: ' / ${rupiah(est)}',
                      style: TextStyle(fontSize: 12.5, color: p.inkSoft)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 5),
          RkProgress(
              value: pct.toDouble(),
              color: (over || unplanned) ? RkColors.expense : col,
              height: 6),
        ],
      ),
    );
  }
}

class _TripTxRow extends StatelessWidget {
  final Tx tx;
  final TxCategory? cat;
  final VoidCallback onTap;
  const _TripTxRow({required this.tx, required this.cat, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final col = cat != null ? Color(cat!.color) : p.inkSoft;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 9,
              height: 9,
              margin: const EdgeInsets.only(top: 5),
              decoration: BoxDecoration(color: col, shape: BoxShape.circle),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tx.note.isEmpty ? (cat?.name ?? '-') : tx.note,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                          color: p.ink)),
                  Text('${cat?.name ?? '-'} · ${tanggal(tx.date)}',
                      style: TextStyle(fontSize: 12, color: p.inkSoft)),
                ],
              ),
            ),
            Text('−${rupiah(tx.amount)}',
                style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                    color: RkColors.expense)),
          ],
        ),
      ),
    );
  }
}

/// Sheet ekspor trip → Rencana/Persiapan (PDF/JPG) & Excel.
class _TripExportSheet extends ConsumerWidget {
  final Trip trip;
  final int tab;
  const _TripExportSheet({required this.trip, required this.tab});

  Future<void> _run(BuildContext context, WidgetRef ref,
      Future<void> Function(AppState) fn) async {
    Navigator.pop(context);
    rkToast(context, 'Menyiapkan berkas…');
    try {
      await fn(ref.read(storeProvider));
    } catch (_) {
      if (context.mounted) rkToast(context, 'Gagal membuat berkas.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SheetHeader(title: 'Ekspor Perjalanan'),
        Text('Rencana & Persiapan sebagai gambar/PDF. Excel memuat keduanya.',
            style: TextStyle(fontSize: 12, color: p.inkSoft, height: 1.5)),
        const SizedBox(height: 14),
        _row(context, ref, Icons.calendar_month_outlined, RkColors.teal,
            'Rencana → PDF', 'Kartu itinerary siap cetak',
            (s) => exportTripVisual(s, trip, 'plan', 'pdf')),
        _row(context, ref, Icons.image_outlined, RkColors.clay,
            'Rencana → JPG', 'Gambar untuk dibagikan',
            (s) => exportTripVisual(s, trip, 'plan', 'jpg')),
        _row(context, ref, Icons.checklist_outlined, RkColors.income,
            'Persiapan → PDF', 'Checklist bawaan dengan progres',
            (s) => exportTripVisual(s, trip, 'prep', 'pdf')),
        _row(context, ref, Icons.image_outlined, RkColors.sage,
            'Persiapan → JPG', 'Gambar checklist',
            (s) => exportTripVisual(s, trip, 'prep', 'jpg')),
        _row(context, ref, Icons.grid_on_outlined, RkColors.goldDark,
            'Excel (.xls)', '2 sheet: Rencana · Persiapan',
            (s) => exportTripXls(s, trip)),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _row(BuildContext context, WidgetRef ref, IconData icon, Color color,
      String title, String sub, Future<void> Function(AppState) fn) {
    final p = context.rk;
    return InkWell(
      onTap: () => _run(context, ref, fn),
      borderRadius: BorderRadius.circular(RkRadius.md),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(RkRadius.md),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: p.ink)),
                  Text(sub,
                      style: TextStyle(fontSize: 12, color: p.inkSoft)),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: p.inkSoft),
          ],
        ),
      ),
    );
  }
}
class _TSum extends StatelessWidget {
  final String label, value;
  final Color? color;
  const _TSum({required this.label, required this.value, this.color});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Expanded(
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: p.inkSoft)),
          const SizedBox(height: 3),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: color ?? p.ink)),
        ],
      ),
    );
  }
}

class _SegmentCard extends ConsumerWidget {
  final Trip trip;
  final Segment seg;
  const _SegmentCard({required this.trip, required this.seg});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final est = seg.estItems.fold(0, (a, e) => a + e.amount);
    final timeStr = seg.startTime != null
        ? jam(seg.startTime!.h, seg.startTime!.m)
        : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RkCard(
        padding: const EdgeInsets.all(12),
        onTap: () =>
            showRkSheet(context, SegmentSheet(tripId: trip.id, edit: seg)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(transportIcon(seg.transport),
                    size: 18, color: RkColors.clay),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(seg.activity,
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: p.ink)),
                ),
                if (est > 0)
                  Text(rupiah(est),
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: p.inkSoft)),
              ],
            ),
            const SizedBox(height: 3),
            Text(
                [if (timeStr.isNotEmpty) timeStr, seg.location]
                    .where((x) => x.isNotEmpty)
                    .join(' · '),
                style: TextStyle(fontSize: 12, color: p.inkSoft)),
            if (seg.prep.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final pr in seg.prep)
                    GestureDetector(
                      onTap: () {
                        pr.done = !pr.done;
                        ref.read(storeProvider.notifier).updateTrip(trip);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 5),
                        decoration: BoxDecoration(
                          color: pr.done
                              ? RkColors.income.withOpacity(0.14)
                              : p.surfaceHigh,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                                pr.done
                                    ? Icons.check_circle
                                    : Icons.circle_outlined,
                                size: 13,
                                color: pr.done
                                    ? RkColors.income
                                    : p.inkSoft),
                            const SizedBox(width: 4),
                            Text(pr.text,
                                style: TextStyle(
                                    fontSize: 11.5,
                                    color: pr.done
                                        ? RkColors.income
                                        : p.ink,
                                    decoration: pr.done
                                        ? TextDecoration.lineThrough
                                        : null)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---- Trip sheet ----
class TripSheet extends ConsumerStatefulWidget {
  final Trip? edit;
  const TripSheet({super.key, this.edit});
  @override
  ConsumerState<TripSheet> createState() => _TripSheetState();
}

class _TripSheetState extends ConsumerState<TripSheet> {
  late TextEditingController _dest, _note;
  late DateTime _start, _end;
  late String _by;

  @override
  void initState() {
    super.initState();
    final acc = ref.read(activeAccountProvider)!;
    final e = widget.edit;
    _dest = TextEditingController(text: e?.dest ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _start = e?.start ?? finToday();
    _end = e?.end ?? finToday().add(const Duration(days: 2));
    _by = e?.by ?? acc.key;
  }

  @override
  void dispose() {
    _dest.dispose();
    _note.dispose();
    super.dispose();
  }

  void _save() {
    if (_dest.text.isEmpty) {
      rkToast(context, 'Tujuan belum diisi');
      return;
    }
    final store = ref.read(storeProvider.notifier);
    final t = Trip(
      id: widget.edit?.id ?? newId('tr'),
      dest: _dest.text,
      note: _note.text,
      start: _start,
      end: _end,
      by: _by,
      matrixId: widget.edit?.matrixId,
      segments: widget.edit?.segments ?? [],
    );
    if (widget.edit != null) {
      store.updateTrip(t);
    } else {
      store.addTrip(t);
    }
    Navigator.pop(context);
    rkToast(context, 'Trip disimpan');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetHeader(
          title: widget.edit != null ? 'Edit Trip' : 'Tambah Trip',
          trailing: widget.edit != null
              ? IconButton(
                  icon: const Icon(Icons.delete_outline, color: RkColors.maroon),
                  onPressed: () {
                    ref.read(storeProvider.notifier).deleteTrip(widget.edit!.id);
                    Navigator.pop(context);
                    rkToast(context, 'Trip dihapus');
                  },
                )
              : null,
        ),
        const FieldLabel('Tujuan'),
        RkField(controller: _dest, hint: 'mis. Pantai Parangtritis'),
        const SizedBox(height: 14),
        const FieldLabel('Catatan'),
        RkField(controller: _note, hint: 'opsional'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Mulai'),
                  DateField(
                      value: _start,
                      onChanged: (d) => setState(() => _start = d)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Selesai'),
                  DateField(
                      value: _end,
                      onChanged: (d) => setState(() => _end = d)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const FieldLabel('Dibuat oleh'),
        AccountToggle(value: _by, onChanged: (v) => setState(() => _by = v)),
        const SizedBox(height: 18),
        RkButton(
          label: 'Simpan',
          color: RkColors.clay,
          onTap: _save,
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

// ---- Segment sheet ----
class SegmentSheet extends ConsumerStatefulWidget {
  final String tripId;
  final Segment? edit;
  const SegmentSheet({super.key, required this.tripId, this.edit});
  @override
  ConsumerState<SegmentSheet> createState() => _SegmentSheetState();
}

class _SegmentSheetState extends ConsumerState<SegmentSheet> {
  late TextEditingController _activity, _location, _prepText;
  late DateTime _date;
  int? _h, _m;
  String _transport = 'mobil';
  final List<PrepItem> _prep = [];

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _activity = TextEditingController(text: e?.activity ?? '');
    _location = TextEditingController(text: e?.location ?? '');
    _prepText = TextEditingController();
    _date = e?.date ?? finToday();
    _h = e?.startTime?.h;
    _m = e?.startTime?.m;
    _transport = e?.transport ?? 'mobil';
    if (e != null) {
      _prep.addAll(e.prep.map((p) => PrepItem(id: p.id, text: p.text, done: p.done)));
    }
  }

  @override
  void dispose() {
    _activity.dispose();
    _location.dispose();
    _prepText.dispose();
    super.dispose();
  }

  void _save() {
    if (_activity.text.isEmpty) {
      rkToast(context, 'Aktivitas belum diisi');
      return;
    }
    final store = ref.read(storeProvider.notifier);
    final trip = ref.read(storeProvider).trips.firstWhere((t) => t.id == widget.tripId);
    final seg = Segment(
      id: widget.edit?.id ?? newId('sg'),
      date: _date,
      startTime: (_h != null && _m != null) ? Hm(_h!, _m!) : null,
      mode: widget.edit?.mode ?? 'until',
      endTime: widget.edit?.endTime,
      durationMin: widget.edit?.durationMin,
      location: _location.text,
      transport: _transport,
      activity: _activity.text,
      estItems: widget.edit?.estItems ?? [],
      prep: _prep,
    );
    final segs = [...trip.segments];
    final idx = segs.indexWhere((x) => x.id == seg.id);
    if (idx >= 0) {
      segs[idx] = seg;
    } else {
      segs.add(seg);
    }
    store.updateTrip(Trip(
      id: trip.id,
      dest: trip.dest,
      note: trip.note,
      start: trip.start,
      end: trip.end,
      by: trip.by,
      matrixId: trip.matrixId,
      segments: segs,
    ));
    Navigator.pop(context);
    rkToast(context, 'Segmen disimpan');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetHeader(
            title: widget.edit != null ? 'Edit Segmen' : 'Tambah Segmen'),
        const FieldLabel('Aktivitas'),
        RkField(controller: _activity, hint: 'mis. Main pasir & foto sunset'),
        const SizedBox(height: 14),
        const FieldLabel('Lokasi'),
        RkField(controller: _location, hint: 'mis. Bibir Pantai'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Tanggal'),
                  DateField(
                      value: _date,
                      onChanged: (d) => setState(() => _date = d)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Jam mulai'),
                  TimeFieldOptional(
                    h: _h,
                    m: _m,
                    onChanged: (h, m) => setState(() {
                      _h = h;
                      _m = m;
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const FieldLabel('Transportasi'),
        RkSegmented<String>(
          options: const [
            ('mobil', 'Mobil'),
            ('pesawat', 'Pesawat'),
            ('jalan', 'Jalan'),
          ],
          value: ['mobil', 'pesawat', 'jalan'].contains(_transport)
              ? _transport
              : 'mobil',
          onChanged: (v) => setState(() => _transport = v),
        ),
        const SizedBox(height: 14),
        const FieldLabel('Bawaan (checklist)'),
        for (final pr in _prep)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(
                    child: Text(pr.text,
                        style: TextStyle(color: p.ink))),
                GestureDetector(
                  onTap: () => setState(() => _prep.remove(pr)),
                  child: Icon(Icons.close, size: 16, color: p.inkSoft),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
                child: RkField(
                    controller: _prepText, hint: 'Tambah item bawaan…')),
            const SizedBox(width: 8),
            RkButton(
              label: 'Tambah',
              color: RkColors.teal,
              onTap: () {
                if (_prepText.text.isNotEmpty) {
                  setState(() {
                    _prep.add(PrepItem(
                        id: newId('pr'), text: _prepText.text));
                    _prepText.clear();
                  });
                }
              },
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            ),
          ],
        ),
        const SizedBox(height: 18),
        RkButton(
          label: 'Simpan',
          color: RkColors.clay,
          onTap: _save,
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
