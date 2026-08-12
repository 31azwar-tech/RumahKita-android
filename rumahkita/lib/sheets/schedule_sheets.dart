import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/today.dart';
import '../models/schedule.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/pickers.dart';

const _recurUnits = [
  ('hari', 'Hari'),
  ('minggu', 'Minggu'),
  ('bulan', 'Bulan'),
  ('tahun', 'Tahun'),
];

class EventSheet extends ConsumerStatefulWidget {
  final EventItem? edit;
  final DateTime? defaultDate;
  const EventSheet({super.key, this.edit, this.defaultDate});
  @override
  ConsumerState<EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends ConsumerState<EventSheet> {
  late TextEditingController _title, _note;
  late TextEditingController _recurCtl;
  late DateTime _date;
  int? _h, _m;
  late String _catId;
  late int _biaya;
  late bool _recurOn;
  int _recurN = 1;
  String _recurUnit = 'bulan';
  late String _by;

  @override
  void initState() {
    super.initState();
    final s = ref.read(storeProvider);
    final acc = ref.read(activeAccountProvider)!;
    final e = widget.edit;
    _title = TextEditingController(text: e?.title ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _date = e?.date ?? widget.defaultDate ?? finToday();
    _h = e?.time?.h;
    _m = e?.time?.m;
    _catId = e?.categoryId ?? (s.eventCats.isNotEmpty ? s.eventCats.first.id : 'k1');
    _biaya = e?.biaya ?? 0;
    _recurOn = e?.recur.aktif ?? false;
    _recurN = e?.recur.n ?? 1;
    _recurUnit = e?.recur.unit ?? 'bulan';
    _recurCtl = TextEditingController(text: '$_recurN');
    _by = e?.by ?? acc.key;
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _recurCtl.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.isEmpty) {
      rkToast(context, 'Judul acara belum diisi');
      return;
    }
    final store = ref.read(storeProvider.notifier);
    final e = EventItem(
      id: widget.edit?.id ?? newId('e'),
      title: _title.text,
      date: _date,
      time: (_h != null && _m != null) ? Hm(_h!, _m!) : null,
      categoryId: _catId,
      note: _note.text,
      recur: Recur(aktif: _recurOn, n: int.tryParse(_recurCtl.text) ?? 1, unit: _recurUnit),
      biaya: _biaya,
      done: widget.edit?.done ?? false,
      by: _by,
    );
    if (widget.edit != null) {
      store.updateEvent(e);
    } else {
      store.addEvent(e);
    }
    Navigator.pop(context);
    rkToast(context, 'Acara disimpan');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final cats = ref.watch(storeProvider).eventCats;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetHeader(
          title: widget.edit != null ? 'Edit Acara' : 'Tambah Acara',
          trailing: widget.edit != null
              ? IconButton(
                  icon: const Icon(Icons.delete_outline, color: RkColors.maroon),
                  onPressed: () {
                    ref.read(storeProvider.notifier).deleteEvent(widget.edit!.id);
                    Navigator.pop(context);
                    rkToast(context, 'Acara dihapus');
                  },
                )
              : null,
        ),
        const FieldLabel('Judul'),
        RkField(controller: _title, hint: 'mis. Bayar listrik'),
        const SizedBox(height: 14),
        const FieldLabel('Kategori'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in cats)
              GestureDetector(
                onTap: () => setState(() => _catId = c.id),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: _catId == c.id
                        ? Color(c.color).withOpacity(0.12)
                        : p.surface,
                    border: Border.all(
                        color:
                            _catId == c.id ? Color(c.color) : p.line),
                    borderRadius: BorderRadius.circular(RkRadius.sm),
                  ),
                  child: Text(c.label,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _catId == c.id ? Color(c.color) : p.ink)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Tanggal'),
                  DateField(
                      value: _date, onChanged: (d) => setState(() => _date = d)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Jam (opsional)'),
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
        const FieldLabel('Catatan'),
        RkField(controller: _note, hint: 'opsional'),
        const SizedBox(height: 14),
        const FieldLabel('Biaya (→ Matrix bila > 0)'),
        MoneyInput(value: _biaya, onChanged: (v) => _biaya = v),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: Text('Berulang',
                  style: TextStyle(fontWeight: FontWeight.w600, color: p.ink)),
            ),
            Switch(
              value: _recurOn,
              activeColor: RkColors.gold,
              onChanged: (v) => setState(() => _recurOn = v),
            ),
          ],
        ),
        if (_recurOn) ...[
          Row(
            children: [
              const Text('Setiap '),
              const SizedBox(width: 8),
              SizedBox(
                width: 56,
                child: RkField(
                  controller: _recurCtl,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: RkSegmented<String>(
                  options: _recurUnits,
                  value: _recurUnit,
                  onChanged: (v) => setState(() => _recurUnit = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        const FieldLabel('Dibuat oleh'),
        AccountToggle(value: _by, onChanged: (v) => setState(() => _by = v)),
        const SizedBox(height: 18),
        RkButton(
          label: 'Simpan',
          onTap: _save,
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class MaintenanceSheet extends ConsumerStatefulWidget {
  final Maintenance? edit;
  const MaintenanceSheet({super.key, this.edit});
  @override
  ConsumerState<MaintenanceSheet> createState() => _MaintenanceSheetState();
}

class _MaintenanceSheetState extends ConsumerState<MaintenanceSheet> {
  late TextEditingController _name, _interval;
  String _unit = 'bulan';
  late DateTime _last;
  late int _biaya;
  late String _by;

  @override
  void initState() {
    super.initState();
    final acc = ref.read(activeAccountProvider)!;
    final e = widget.edit;
    _name = TextEditingController(text: e?.name ?? '');
    _interval = TextEditingController(text: '${e?.intervalN ?? 1}');
    _unit = e?.intervalUnit ?? 'bulan';
    _last = e?.last ?? finToday();
    _biaya = e?.biaya ?? 0;
    _by = e?.by ?? acc.key;
  }

  @override
  void dispose() {
    _name.dispose();
    _interval.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.isEmpty) {
      rkToast(context, 'Nama perawatan belum diisi');
      return;
    }
    final store = ref.read(storeProvider.notifier);
    final m = Maintenance(
      id: widget.edit?.id ?? newId('mt'),
      name: _name.text,
      intervalN: int.tryParse(_interval.text) ?? 1,
      intervalUnit: _unit,
      last: _last,
      biaya: _biaya,
      done: widget.edit?.done ?? false,
      by: _by,
    );
    if (widget.edit != null) {
      store.updateMaintenance(m);
    } else {
      store.addMaintenance(m);
    }
    Navigator.pop(context);
    rkToast(context, 'Perawatan disimpan');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetHeader(
          title: widget.edit != null ? 'Edit Perawatan' : 'Tambah Perawatan',
          trailing: widget.edit != null
              ? IconButton(
                  icon: const Icon(Icons.delete_outline, color: RkColors.maroon),
                  onPressed: () {
                    ref
                        .read(storeProvider.notifier)
                        .deleteMaintenance(widget.edit!.id);
                    Navigator.pop(context);
                    rkToast(context, 'Perawatan dihapus');
                  },
                )
              : null,
        ),
        const FieldLabel('Nama'),
        RkField(controller: _name, hint: 'mis. Servis AC'),
        const SizedBox(height: 14),
        Row(
          children: [
            SizedBox(
              width: 70,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Tiap'),
                  RkField(
                      controller: _interval,
                      keyboardType: TextInputType.number),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Satuan'),
                  RkSegmented<String>(
                    options: _recurUnits,
                    value: _unit,
                    onChanged: (v) => setState(() => _unit = v),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const FieldLabel('Terakhir dilakukan'),
        DateField(value: _last, onChanged: (d) => setState(() => _last = d)),
        const SizedBox(height: 14),
        const FieldLabel('Biaya (→ Matrix bila > 0)'),
        MoneyInput(value: _biaya, onChanged: (v) => _biaya = v),
        const SizedBox(height: 14),
        const FieldLabel('Dibuat oleh'),
        AccountToggle(value: _by, onChanged: (v) => setState(() => _by = v)),
        const SizedBox(height: 18),
        RkButton(
          label: 'Simpan',
          onTap: _save,
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
