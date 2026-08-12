import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/today.dart';
import '../models/finance.dart';
import '../models/schedule.dart' show Hm;
import '../models/travel.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/icons.dart';
import '../widgets/pickers.dart';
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
class _TripDetail extends ConsumerWidget {
  final Trip trip;
  final VoidCallback onBack;
  const _TripDetail({required this.trip, required this.onBack});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final t = s.trips.where((x) => x.id == trip.id).firstOrNull ?? trip;
    final est = tripEst(t);
    final actual = tripActual(s.transactions, t);
    final over = actual > est && est > 0;
    final selisih = (est - actual).abs();

    // group segments by day
    final byDay = <String, List<Segment>>{};
    for (final sg in t.segments) {
      final k = '${sg.date.year}-${sg.date.month}-${sg.date.day}';
      (byDay[k] ??= []).add(sg);
    }
    final days = byDay.keys.toList()
      ..sort((a, b) {
        final da = byDay[a]!.first.date, db = byDay[b]!.first.date;
        return da.compareTo(db);
      });

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 18, 4),
              child: Row(
                children: [
                  IconButton(
                      icon: const Icon(Icons.chevron_left,
                          color: RkColors.teal),
                      onPressed: onBack),
                  Expanded(
                    child: Text(t.dest,
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                            color: p.ink)),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: p.ink),
                    onPressed: () =>
                        showRkSheet(context, TripSheet(edit: t)),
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
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Agenda per Hari',
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: p.ink)),
                      RkButton(
                        label: '+ Segmen',
                        color: RkColors.clay,
                        onTap: () => showRkSheet(
                            context, SegmentSheet(tripId: t.id)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < days.length; i++) ...[
                    Text(
                        'Hari ${i + 1} · ${tanggal(byDay[days[i]]!.first.date)}',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: RkColors.clay)),
                    const SizedBox(height: 8),
                    for (final sg in byDay[days[i]]!)
                      _SegmentCard(trip: t, seg: sg),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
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
