import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/today.dart';
import '../logic/trip_calc.dart';
import '../models/finance.dart';
import '../models/travel.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/icons.dart';
import '../widgets/pickers.dart';

/// Sheet catat/edit transaksi. [presetTrip] mengisi awal ke mode Travel
/// (dipakai tombol "Catat pengeluaran trip ini").
class TxSheet extends ConsumerStatefulWidget {
  final Tx? edit;
  final String? presetTrip;
  const TxSheet({super.key, this.edit, this.presetTrip});
  @override
  ConsumerState<TxSheet> createState() => _TxSheetState();
}

class _TxSheetState extends ConsumerState<TxSheet> {
  late TxType _type;
  late String _mode; // 'default' | 'travel'
  late String? _catId;
  late int _amount;
  late TextEditingController _note;
  late DateTime _date;
  late String _by;

  int _dk(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  @override
  void initState() {
    super.initState();
    final s = ref.read(storeProvider);
    final acc = ref.read(activeAccountProvider)!;
    final e = widget.edit;
    _type = e != null
        ? (s.categories
                .firstWhere((c) => c.id == e.categoryId,
                    orElse: () => s.categories.first)
                .type)
        : TxType.expense;

    // tanggal awal: saat preset trip, isi tanggal di rentang trip agar auto-cocok
    final presetObj =
        widget.presetTrip == null ? null : _tripById(s.trips, widget.presetTrip!);
    if (e != null) {
      _date = e.date;
    } else if (presetObj != null) {
      final now = finToday();
      final kn = _dk(now), ka = _dk(presetObj.start), kb = _dk(presetObj.end);
      _date = (kn >= ka && kn <= kb) ? now : presetObj.start;
    } else {
      _date = finToday();
    }

    final cats = s.categories.where((c) => c.type == _type).toList();
    _catId = e?.categoryId ?? (cats.isNotEmpty ? cats.first.id : null);
    _amount = e?.amount ?? 0;
    _note = TextEditingController(text: e?.note ?? '');
    _by = e?.by ?? acc.key;

    final autoTravel = (e?.tripId != null) ||
        widget.presetTrip != null ||
        tripForDate(s.trips, _date) != null;
    _mode = autoTravel ? 'travel' : 'default';
  }

  Trip? _tripById(List<Trip> trips, String id) {
    for (final t in trips) {
      if (t.id == id) return t;
    }
    return null;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save(Trip? matched) {
    final store = ref.read(storeProvider.notifier);
    if (_catId == null || _amount <= 0) {
      rkToast(context, 'Lengkapi kategori & nominal');
      return;
    }
    final tx = Tx(
      id: widget.edit?.id ?? newId('t'),
      categoryId: _catId!,
      amount: _amount,
      date: _date,
      note: _note.text.isEmpty ? '(tanpa catatan)' : _note.text,
      by: _by,
      tripId: matched?.id,
    );
    if (widget.edit != null) {
      store.updateTx(tx);
    } else {
      store.addTx(tx);
    }
    Navigator.pop(context);
    rkToast(
        context,
        matched != null
            ? 'Tercatat → trip "${matched.dest}"'
            : (widget.edit != null ? 'Transaksi diperbarui' : 'Transaksi dicatat'));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final cats = s.categories.where((c) => c.type == _type).toList();
    if (_catId != null && !cats.any((c) => c.id == _catId)) {
      _catId = cats.isNotEmpty ? cats.first.id : null;
    }

    final travel = _type == TxType.expense && _mode == 'travel';
    final autoTrip = travel ? tripForDate(s.trips, _date) : null;
    final keptTrip = (travel &&
            autoTrip == null &&
            widget.edit?.tripId != null)
        ? _tripById(s.trips, widget.edit!.tripId!)
        : null;
    final matched = autoTrip ?? keptTrip;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetHeader(
          title: widget.edit != null ? 'Edit Transaksi' : 'Catat Transaksi',
          trailing: widget.edit != null
              ? IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: RkColors.maroon),
                  onPressed: () {
                    ref
                        .read(storeProvider.notifier)
                        .deleteTx(widget.edit!.id);
                    Navigator.pop(context);
                    rkToast(context, 'Transaksi dihapus');
                  },
                )
              : null,
        ),
        RkSegmented<TxType>(
          options: const [
            (TxType.expense, 'Pengeluaran'),
            (TxType.income, 'Pemasukan'),
          ],
          value: _type,
          onChanged: (v) => setState(() => _type = v),
        ),
        const SizedBox(height: 14),
        if (_type == TxType.expense) ...[
          const FieldLabel('Jenis pencatatan'),
          RkSegmented<String>(
            options: const [
              ('default', 'Default'),
              ('travel', 'Travel'),
            ],
            value: _mode,
            onChanged: (v) => setState(() => _mode = v),
          ),
          const SizedBox(height: 7),
          Text(
            travel
                ? '✈ Travel: otomatis masuk trip sesuai tanggal. Aktual per kategori → over/under, dikecualikan dari saldo & "Cukup ~hari".'
                : 'Default: pengeluaran rumah tangga biasa.',
            style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: travel ? RkColors.clay : p.inkSoft),
          ),
          const SizedBox(height: 14),
        ],
        if (travel) ...[
          const FieldLabel('Untuk trip (otomatis dari tanggal)'),
          _TripHint(
              autoTrip: autoTrip, keptTrip: keptTrip, hasTrips: s.trips.isNotEmpty),
          const SizedBox(height: 14),
        ],
        const FieldLabel('Kategori'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in cats)
              _CatChip(
                cat: c,
                selected: _catId == c.id,
                onTap: () => setState(() => _catId = c.id),
              ),
          ],
        ),
        const SizedBox(height: 14),
        const FieldLabel('Nominal'),
        MoneyInput(value: _amount, onChanged: (v) => _amount = v),
        const SizedBox(height: 14),
        const FieldLabel('Catatan'),
        RkField(controller: _note, hint: 'mis. Belanja bulanan'),
        const SizedBox(height: 14),
        const FieldLabel('Tanggal'),
        DateField(value: _date, onChanged: (d) => setState(() => _date = d)),
        const SizedBox(height: 14),
        const FieldLabel('Dicatat oleh'),
        AccountToggle(value: _by, onChanged: (v) => setState(() => _by = v)),
        const SizedBox(height: 18),
        RkButton(
          label: widget.edit != null
              ? 'Simpan Perubahan'
              : (travel ? 'Catat Pengeluaran Travel' : 'Catat'),
          color: travel ? RkColors.clay : RkColors.gold,
          onTap: () => _save(travel ? matched : null),
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _TripHint extends StatelessWidget {
  final Trip? autoTrip;
  final Trip? keptTrip;
  final bool hasTrips;
  const _TripHint(
      {required this.autoTrip, required this.keptTrip, required this.hasTrips});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    if (autoTrip != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: RkColors.clay.withOpacity(0.07),
          border: Border.all(color: RkColors.clay.withOpacity(0.35)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Text('🎒', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(autoTrip!.dest,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: RkColors.clay)),
                  Text('${tanggal(autoTrip!.start)} – ${tanggal(autoTrip!.end)}',
                      style: TextStyle(fontSize: 12, color: p.inkSoft)),
                ],
              ),
            ),
            const Icon(Icons.check, size: 18, color: RkColors.clay),
          ],
        ),
      );
    }
    if (keptTrip != null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: RkColors.gold.withOpacity(0.10),
          border: Border.all(color: RkColors.gold.withOpacity(0.4)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Text('🎒', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(keptTrip!.dest,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: RkColors.goldDark)),
                  Text(
                      'Di luar rentang tanggal — tetap ditautkan. Pilih "Default" untuk melepas.',
                      style: TextStyle(
                          fontSize: 11, height: 1.4, color: p.inkSoft)),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule_outlined, size: 16, color: p.inkSoft),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
                hasTrips
                    ? 'Tidak ada trip pada tanggal ini. Pilih tanggal di dalam rentang trip agar otomatis masuk hitungan trip.'
                    : 'Belum ada trip. Buat dulu di Traveling.',
                style: TextStyle(fontSize: 13, height: 1.5, color: p.inkSoft)),
          ),
        ],
      ),
    );
  }
}

class _CatChip extends StatelessWidget {
  final TxCategory cat;
  final bool selected;
  final VoidCallback onTap;
  const _CatChip(
      {required this.cat, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final col = Color(cat.color);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? col.withOpacity(0.10) : p.surface,
          border: Border.all(color: selected ? col : p.line),
          borderRadius: BorderRadius.circular(RkRadius.sm),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(rkIcon(cat.icon),
                size: 15, color: selected ? col : p.inkSoft),
            const SizedBox(width: 6),
            Text(cat.name,
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: selected ? col : p.ink)),
          ],
        ),
      ),
    );
  }
}
