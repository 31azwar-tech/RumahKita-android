import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/today.dart';
import '../models/finance.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import '../widgets/pickers.dart';

/// Sheet catat/edit transaksi.
class TxSheet extends ConsumerStatefulWidget {
  final Tx? edit;
  const TxSheet({super.key, this.edit});
  @override
  ConsumerState<TxSheet> createState() => _TxSheetState();
}

class _TxSheetState extends ConsumerState<TxSheet> {
  late TxType _type;
  late String? _catId;
  late int _amount;
  late TextEditingController _note;
  late DateTime _date;
  late String _by;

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
    final cats = s.categories.where((c) => c.type == _type).toList();
    _catId = e?.categoryId ?? (cats.isNotEmpty ? cats.first.id : null);
    _amount = e?.amount ?? 0;
    _note = TextEditingController(text: e?.note ?? '');
    _date = e?.date ?? finToday();
    _by = e?.by ?? acc.key;
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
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
    );
    if (widget.edit != null) {
      store.updateTx(tx);
    } else {
      store.addTx(tx);
    }
    Navigator.pop(context);
    rkToast(context,
        widget.edit != null ? 'Transaksi diperbarui' : 'Transaksi dicatat');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final cats = s.categories.where((c) => c.type == _type).toList();
    if (_catId != null && !cats.any((c) => c.id == _catId)) {
      _catId = cats.isNotEmpty ? cats.first.id : null;
    }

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
          label: widget.edit != null ? 'Simpan Perubahan' : 'Catat',
          onTap: _save,
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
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
