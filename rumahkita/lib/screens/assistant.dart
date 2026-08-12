import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/finance_logic.dart';
import '../logic/today.dart';
import '../models/finance.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import 'goals.dart' show OverlayHeader;

/// Asisten sederhana berbasis aturan (offline). Membaca ringkasan periode
/// berjalan lalu memberi saran — meniru pola function-calling tanpa LLM.
class AssistantScreen extends ConsumerWidget {
  const AssistantScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final calc = s.calc;
    final today = finToday();
    final nowPer = calc.periodOf(today);
    final y = nowPer.y, m = nowPer.m;

    final pemasukan = calc.totalIncome(y, m);
    final pengeluaran = calc.totalExpense(y, m);
    final saldo = pemasukan - pengeluaran;

    // kategori terbesar
    final expCats = s.categories.where((c) => c.type == TxType.expense);
    (TxCategory, int)? top;
    for (final c in expCats) {
      final v = calc.expenseByCategory(c.id, y, m);
      if (v > 0 && (top == null || v > top!.$2)) top = (c, v);
    }

    final budget = s.settings.budgetLimits[periodKey(y, m)] ?? 0;
    final tips = <String>[];
    if (top != null) {
      tips.add(
          'Kategori terbesar periode ini: "${top!.$1.name}" (${rupiah(top!.$2)}). Tinjau apakah bisa dihemat.');
    }
    tips.add(
        'Sisihkan untuk goal di awal periode, bukan dari sisa akhir bulan.');
    if (budget > 0 && pengeluaran > budget) {
      tips.add(
          'Pengeluaran (${rupiah(pengeluaran)}) sudah melewati batas anggaran (${rupiah(budget)}). Tahan pembelian non-esensial.');
    } else if (budget > 0) {
      final sisaBudget = budget - pengeluaran;
      tips.add('Sisa anggaran periode ini: ${rupiah(sisaBudget)}.');
    }
    tips.add(
        'Tunda item kuadran "Nanti Saja" di Matrix bila arus kas ketat.');
    tips.add('Pantau "Cukup ~X hari" di Beranda untuk laju belanja harian.');

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            const OverlayHeader(title: 'AI Asisten'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [RkColors.sage, RkColors.teal],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(RkRadius.lg),
                      boxShadow: rkShadow(p.brightness),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.auto_awesome_outlined,
                                color: Colors.white, size: 22),
                            SizedBox(width: 8),
                            Text('Ringkasan Periode',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(calc.periodLabel(y, m),
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 12)),
                        const SizedBox(height: 14),
                        _SnapRow(label: 'Pemasukan', value: rupiah(pemasukan)),
                        _SnapRow(
                            label: 'Pengeluaran', value: rupiah(pengeluaran)),
                        _SnapRow(
                            label: 'Saldo',
                            value: rupiah(saldo),
                            bold: true),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Saran',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: p.ink)),
                  const SizedBox(height: 10),
                  for (final tip in tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: RkCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.tips_and_updates_outlined,
                                size: 18, color: RkColors.gold),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(tip,
                                  style: TextStyle(
                                      fontSize: 14,
                                      height: 1.5,
                                      color: p.ink)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                      'Asisten ini bekerja offline berbasis aturan. Saat integrasi model daring, snapshot ringkas periode dikirim sebagai konteks.',
                      style: TextStyle(fontSize: 12, color: p.inkSoft)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SnapRow extends StatelessWidget {
  final String label, value;
  final bool bold;
  const _SnapRow(
      {required this.label, required this.value, this.bold = false});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text(value,
              style: TextStyle(
                  color: Colors.white,
                  fontSize: bold ? 16 : 14,
                  fontWeight: bold ? FontWeight.w800 : FontWeight.w600)),
        ],
      ),
    );
  }
}
