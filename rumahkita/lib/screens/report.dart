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
import '../widgets/icons.dart';
import '../widgets/period_nav.dart';
import 'goals.dart' show OverlayHeader;

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});
  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  int _pOff = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final calc = s.calc;
    final today = finToday();
    final nowPer = calc.periodOf(today);
    final cur = shiftPeriod(nowPer.y, nowPer.m, _pOff);
    final year = cur.y, month = cur.m;

    final pemasukan = calc.totalIncome(year, month);
    final pengeluaran = calc.totalExpense(year, month);
    final saldo = pemasukan - pengeluaran;

    // expense by category
    final expCats = s.categories.where((c) => c.type == TxType.expense);
    final rows = <(TxCategory, int)>[];
    for (final c in expCats) {
      final v = calc.expenseByCategory(c.id, year, month);
      if (v > 0) rows.add((c, v));
    }
    rows.sort((a, b) => b.$2.compareTo(a.$2));
    final maxVal = rows.isEmpty ? 1 : rows.first.$2;

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            const OverlayHeader(title: 'Laporan'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
                children: [
                  PeriodNav(
                    label: calc.periodLabel(year, month),
                    isNow: _pOff == 0,
                    onPrev: () => setState(() => _pOff--),
                    onNext: () => setState(() => _pOff++),
                    onNow: () => setState(() => _pOff = 0),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                            label: 'Pemasukan',
                            value: pemasukan,
                            color: RkColors.income),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                            label: 'Pengeluaran',
                            value: pengeluaran,
                            color: RkColors.clay),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  RkCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Saldo periode',
                            style: TextStyle(color: p.inkSoft)),
                        Text(rupiah(saldo),
                            style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                                color: saldo >= 0
                                    ? RkColors.income
                                    : RkColors.expense)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text('Pengeluaran per Kategori',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: p.ink)),
                  const SizedBox(height: 12),
                  if (rows.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 30),
                      child: Center(
                        child: Text('Belum ada pengeluaran periode ini.',
                            style: TextStyle(color: p.inkSoft)),
                      ),
                    )
                  else
                    RkCard(
                      child: Column(
                        children: [
                          for (var i = 0; i < rows.length; i++) ...[
                            _BarRow(
                              cat: rows[i].$1,
                              value: rows[i].$2,
                              maxVal: maxVal,
                              total: pengeluaran,
                            ),
                            if (i < rows.length - 1)
                              const SizedBox(height: 14),
                          ],
                        ],
                      ),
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

class _StatCard extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _StatCard(
      {required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(RkRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w700, fontSize: 12)),
          const SizedBox(height: 4),
          Text(rupiah(value),
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 15, color: p.ink)),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final TxCategory cat;
  final int value, maxVal, total;
  const _BarRow(
      {required this.cat,
      required this.value,
      required this.maxVal,
      required this.total});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final col = Color(cat.color);
    final pctOfMax = maxVal <= 0 ? 0.0 : value / maxVal;
    final pctOfTotal = total <= 0 ? 0 : (value / total * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(rkIcon(cat.icon), size: 16, color: col),
            const SizedBox(width: 8),
            Expanded(
              child: Text(cat.name,
                  style: TextStyle(
                      fontWeight: FontWeight.w600, color: p.ink)),
            ),
            Text('$pctOfTotal%',
                style: TextStyle(fontSize: 12, color: p.inkSoft)),
            const SizedBox(width: 8),
            Text(rupiah(value),
                style: TextStyle(
                    fontWeight: FontWeight.w700, color: p.ink, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 6),
        RkProgress(value: pctOfMax.toDouble(), color: col, height: 8),
      ],
    );
  }
}
