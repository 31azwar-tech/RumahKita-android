import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../models/finance.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import '../widgets/pickers.dart';

const _catIcons = [
  'restaurant', 'cart', 'movie', 'car', 'home', 'bolt',
  'bag', 'wallet', 'gift', 'heart', 'book', 'build'
];
const _catColors = [
  RkColors.clay, RkColors.sage, RkColors.maroon, RkColors.teal,
  RkColors.goldDark, RkColors.gold, RkColors.income, RkColors.lInkSoft
];

class CategorySheet extends ConsumerStatefulWidget {
  final TxCategory? edit;
  final TxType initialType;
  const CategorySheet({super.key, this.edit, this.initialType = TxType.expense});
  @override
  ConsumerState<CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<CategorySheet> {
  late TextEditingController _name;
  late TxType _type;
  late String _icon;
  late int _color;
  late bool _countsAsDaily;
  late int _limit;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _name = TextEditingController(text: e?.name ?? '');
    _type = e?.type ?? widget.initialType;
    _icon = e?.icon ?? 'bag';
    _color = e?.color ?? RkColors.teal.value;
    _countsAsDaily = e?.countsAsDaily ?? false;
    _limit = e?.limit ?? 0;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (_name.text.isEmpty) {
      rkToast(context, 'Nama kategori belum diisi');
      return;
    }
    final store = ref.read(storeProvider.notifier);
    final c = TxCategory(
      id: widget.edit?.id ?? newId('cat'),
      name: _name.text,
      type: _type,
      icon: _icon,
      color: _color,
      countsAsDaily: _countsAsDaily,
      limit: _limit,
    );
    if (widget.edit != null) {
      store.updateCategory(c);
    } else {
      store.addCategory(c);
    }
    Navigator.pop(context);
    rkToast(context, 'Kategori disimpan');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetHeader(
          title: widget.edit != null ? 'Edit Kategori' : 'Tambah Kategori',
          trailing: widget.edit != null
              ? IconButton(
                  icon: const Icon(Icons.delete_outline, color: RkColors.maroon),
                  onPressed: () {
                    ref
                        .read(storeProvider.notifier)
                        .deleteCategory(widget.edit!.id);
                    Navigator.pop(context);
                    rkToast(context, 'Kategori dihapus');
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
        const FieldLabel('Nama'),
        RkField(controller: _name, hint: 'mis. Kesehatan'),
        const SizedBox(height: 14),
        const FieldLabel('Ikon'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final ic in _catIcons)
              GestureDetector(
                onTap: () => setState(() => _icon = ic),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _icon == ic
                        ? Color(_color).withOpacity(0.16)
                        : p.surface,
                    border: Border.all(
                        color: _icon == ic ? Color(_color) : p.line),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(rkIcon(ic),
                      size: 20,
                      color: _icon == ic ? Color(_color) : p.inkSoft),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        const FieldLabel('Warna'),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final col in _catColors)
              GestureDetector(
                onTap: () => setState(() => _color = col.value),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: col,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: _color == col.value ? p.ink : Colors.transparent,
                        width: 2),
                  ),
                  child: _color == col.value
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
              ),
          ],
        ),
        if (_type == TxType.expense) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text('Hitung sebagai konsumsi harian',
                    style: TextStyle(fontWeight: FontWeight.w600, color: p.ink)),
              ),
              Switch(
                value: _countsAsDaily,
                activeColor: RkColors.gold,
                onChanged: (v) => setState(() => _countsAsDaily = v),
              ),
            ],
          ),
          const FieldLabel('Batas kategori (opsional)'),
          MoneyInput(value: _limit, onChanged: (v) => _limit = v),
        ],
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
