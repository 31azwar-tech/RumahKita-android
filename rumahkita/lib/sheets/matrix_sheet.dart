import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/finance_logic.dart';
import '../logic/today.dart';
import '../models/finance.dart';
import '../models/settings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/pickers.dart';

/// Sheet tambah/edit Plan (item Matrix) + budget bulan target.
class MatrixItemSheet extends ConsumerStatefulWidget {
  final MatrixItem? edit;
  const MatrixItemSheet({super.key, this.edit});
  @override
  ConsumerState<MatrixItemSheet> createState() => _MatrixItemSheetState();
}

class _MatrixItemSheetState extends ConsumerState<MatrixItemSheet> {
  late TextEditingController _title;
  late int _amount;
  late String _quadrant;
  late int _year, _month;
  late int _budget;
  late String _by;

  @override
  void initState() {
    super.initState();
    final s = ref.read(storeProvider);
    final acc = ref.read(activeAccountProvider)!;
    final e = widget.edit;
    _title = TextEditingController(text: e?.title ?? '');
    _amount = e?.amount ?? 0;
    _quadrant = e?.quadrant ?? 'p';
    final now = finToday();
    _year = e?.year ?? now.year;
    _month = e?.month ?? now.month;
    _budget = s.monthlyBudget[periodKey(_year, _month)] ?? 0;
    _by = e?.by ?? acc.key;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    final store = ref.read(storeProvider.notifier);
    if (_title.text.isEmpty || _amount <= 0) {
      rkToast(context, 'Lengkapi judul & harga');
      return;
    }
    final item = MatrixItem(
      id: widget.edit?.id ?? newId('m'),
      title: _title.text,
      amount: _amount,
      quadrant: _quadrant,
      year: _year,
      month: _month,
      done: widget.edit?.done ?? false,
      by: _by,
    );
    if (widget.edit != null) {
      store.updateMatrix(item);
    } else {
      store.addMatrix(item);
    }
    store.setBudget(periodKey(_year, _month), _budget);
    Navigator.pop(context);
    rkToast(context,
        widget.edit != null ? 'Plan diperbarui' : 'Plan ditambahkan ke Matrix');
  }

  Future<void> _pickMonth() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime(_year, _month, 1),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      helpText: 'Pilih bulan target',
    );
    if (d != null) {
      setState(() {
        _year = d.year;
        _month = d.month;
        _budget =
            ref.read(storeProvider).monthlyBudget[periodKey(_year, _month)] ?? 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetHeader(
          title: widget.edit != null ? 'Edit Plan' : 'Tambah Plan',
          trailing: widget.edit != null
              ? IconButton(
                  icon: const Icon(Icons.delete_outline,
                      color: RkColors.maroon),
                  onPressed: () {
                    ref
                        .read(storeProvider.notifier)
                        .deleteMatrix(widget.edit!.id);
                    Navigator.pop(context);
                    rkToast(context, 'Plan dihapus');
                  },
                )
              : null,
        ),
        Text(
            'Plan = barang/anggaran yang ingin dibeli. Tersimpan di Matrix & memperbarui budget bulanan.',
            style: TextStyle(fontSize: 12, color: p.inkSoft)),
        const SizedBox(height: 14),
        const FieldLabel('Judul'),
        RkField(controller: _title, hint: 'mis. Kaca film mobil'),
        const SizedBox(height: 14),
        const FieldLabel('Harga rencana'),
        MoneyInput(value: _amount, onChanged: (v) => _amount = v),
        const SizedBox(height: 14),
        const FieldLabel('Kuadran'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final entry in kQuad.entries)
              _QuadChip(
                label: entry.value.label,
                color: Color(entry.value.color),
                selected: _quadrant == entry.key,
                onTap: () => setState(() => _quadrant = entry.key),
              ),
          ],
        ),
        const SizedBox(height: 14),
        const FieldLabel('Bulan target'),
        GestureDetector(
          onTap: _pickMonth,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            decoration: BoxDecoration(
              color: p.surface,
              border: Border.all(color: p.line),
              borderRadius: BorderRadius.circular(RkRadius.sm),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_outlined,
                    size: 16, color: p.inkSoft),
                const SizedBox(width: 10),
                Text('${bulan[_month - 1]} $_year',
                    style: TextStyle(color: p.ink, fontSize: 14)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const FieldLabel('Budget bulan ini'),
        MoneyInput(value: _budget, onChanged: (v) => _budget = v),
        const SizedBox(height: 6),
        Text(
            'Batas belanja bulan target (tampilan Matrix). Angka baru menimpa yang lama.',
            style: TextStyle(fontSize: 11, color: p.inkSoft)),
        const SizedBox(height: 14),
        const FieldLabel('Dibuat oleh'),
        AccountToggle(value: _by, onChanged: (v) => setState(() => _by = v)),
        const SizedBox(height: 18),
        RkButton(
          label: widget.edit != null ? 'Simpan' : 'Tambah Plan',
          onTap: _save,
          color: RkColors.teal,
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _QuadChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;
  const _QuadChip(
      {required this.label,
      required this.color,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? color.withOpacity(0.10) : p.surface,
          border: Border.all(color: selected ? color : p.line),
          borderRadius: BorderRadius.circular(RkRadius.sm),
        ),
        child: Text(label,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: selected ? color : p.ink)),
      ),
    );
  }
}
