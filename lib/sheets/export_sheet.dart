import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/exporter.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';

/// Sheet ekspor Anggaran → PDF / JPG / Excel (mirror sheet ekspor PWA).
class BudgetExportSheet extends ConsumerWidget {
  final int year, month;
  const BudgetExportSheet({super.key, required this.year, required this.month});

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
        const SheetHeader(title: 'Ekspor Anggaran'),
        Text('Ringkasan, pengeluaran per kategori & daftar transaksi periode ini.',
            style: TextStyle(fontSize: 12, color: p.inkSoft, height: 1.5)),
        const SizedBox(height: 14),
        _ExportOpt(
          icon: Icons.picture_as_pdf_outlined,
          color: RkColors.teal,
          title: 'Laporan → PDF',
          sub: 'Rapi & siap cetak/dibagikan',
          onTap: () => _run(context, ref, (s) => exportBudgetPdf(s, year, month)),
        ),
        _ExportOpt(
          icon: Icons.image_outlined,
          color: RkColors.clay,
          title: 'Laporan → JPG',
          sub: 'Gambar untuk dibagikan di chat',
          onTap: () => _run(context, ref, (s) => exportBudgetJpg(s, year, month)),
        ),
        _ExportOpt(
          icon: Icons.grid_on_outlined,
          color: RkColors.goldDark,
          title: 'Excel (.xls)',
          sub: '3 sheet: Ringkasan · Per Kategori · Transaksi',
          onTap: () => _run(context, ref, (s) => exportBudgetXls(s, year, month)),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _ExportOpt extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, sub;
  final VoidCallback onTap;
  const _ExportOpt(
      {required this.icon,
      required this.color,
      required this.title,
      required this.sub,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return InkWell(
      onTap: onTap,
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
