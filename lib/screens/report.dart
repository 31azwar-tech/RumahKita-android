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

/// Laporan — dua tampilan: "1 Tahun" (arus kas 12 bulan) & "Per Bulan"
/// (arus kas + selisih bulan terpilih). Mirror ReportScreen PWA.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});
  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  String _view = 'year'; // 'year' | 'month'
  late int _selM;

  @override
  void initState() {
    super.initState();
    _selM = finToday().month;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final calc = s.calc;
    final year = finToday().year;

    final months = <(int, int, int)>[]; // (m, inc, exp)
    for (var m = 1; m <= 12; m++) {
      months.add((m, calc.totalIncome(year, m), calc.totalExpense(year, m)));
    }
    var rawMax = 1;
    for (final x in months) {
      rawMax = [rawMax, x.$2, x.$3].reduce((a, b) => a > b ? a : b);
    }
    final maxV = niceCeil(rawMax);

    final catMonth = _view == 'month' ? _selM : finToday().month;
    final expByCat = <(TxCategory, int)>[];
    for (final c in s.categories.where((c) => c.type == TxType.expense)) {
      final v = calc.expenseByCategory(c.id, year, catMonth);
      if (v > 0) expByCat.add((c, v));
    }
    expByCat.sort((a, b) => b.$2.compareTo(a.$2));
    final sumExp = expByCat.fold(0, (a, x) => a + x.$2);
    final totalExp = sumExp <= 0 ? 1 : sumExp;

    final mData = months[_selM - 1];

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
                  // toggle 1 Tahun / Per Bulan
                  _PillTabs2(
                    labels: const ['1 Tahun', 'Per Bulan'],
                    current: _view == 'year' ? 0 : 1,
                    onTap: (i) =>
                        setState(() => _view = i == 0 ? 'year' : 'month'),
                  ),
                  const SizedBox(height: 14),
                  if (_view == 'month')
                    _MonthGrid(
                      selected: _selM,
                      onSelect: (m) => setState(() => _selM = m),
                    ),
                  if (_view == 'month') const SizedBox(height: 14),
                  if (_view == 'year')
                    RkCard(
                      child: _YearChart(months: months, maxV: maxV, year: year),
                    )
                  else
                    RkCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Arus Kas · ${bulan[_selM - 1]} $year',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700, color: p.ink)),
                          const SizedBox(height: 14),
                          _FlowRow(
                              label: 'Pemasukan',
                              val: mData.$2,
                              color: RkColors.income,
                              max: [mData.$2, mData.$3, 1]
                                  .reduce((a, b) => a > b ? a : b)),
                          _FlowRow(
                              label: 'Pengeluaran',
                              val: mData.$3,
                              color: RkColors.expense,
                              max: [mData.$2, mData.$3, 1]
                                  .reduce((a, b) => a > b ? a : b)),
                          Container(
                            margin: const EdgeInsets.only(top: 8),
                            padding: const EdgeInsets.only(top: 12),
                            decoration: BoxDecoration(
                              border:
                                  Border(top: BorderSide(color: p.line)),
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Selisih',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: p.ink)),
                                Text(
                                    '${mData.$2 - mData.$3 >= 0 ? '+' : ''}${rupiah(mData.$2 - mData.$3)}',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: mData.$2 - mData.$3 >= 0
                                            ? RkColors.income
                                            : RkColors.expense)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),
                  Text('Pengeluaran per Kategori · ${bulan[catMonth - 1]}',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: p.ink)),
                  const SizedBox(height: 10),
                  if (expByCat.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text('Belum ada pengeluaran bulan ini.',
                            style: TextStyle(color: p.inkSoft)),
                      ),
                    )
                  else
                    for (final row in expByCat)
                      _CatBar(cat: row.$1, val: row.$2, total: totalExp),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _YearChart extends StatelessWidget {
  final List<(int, int, int)> months;
  final int maxV, year;
  const _YearChart(
      {required this.months, required this.maxV, required this.year});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    const h = 130.0;
    const gridN = 4;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Arus Kas $year',
            style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // sumbu Y
            SizedBox(
              width: 34,
              height: h,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i <= gridN; i++)
                    Text(shortRp(maxV - (maxV / gridN) * i),
                        style: TextStyle(fontSize: 9, color: p.inkSoft)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SizedBox(
                height: h,
                child: Stack(
                  children: [
                    // gridlines
                    for (var i = 0; i <= gridN; i++)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: (h / gridN) * i,
                        child: Container(
                            height: 1,
                            color: p.line.withOpacity(i == gridN ? 0.9 : 0.5)),
                      ),
                    // bars
                    Positioned.fill(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final x in months)
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  _Bar(
                                      height: x.$2 / maxV * h,
                                      color: RkColors.income),
                                  const SizedBox(width: 2),
                                  _Bar(
                                      height: x.$3 / maxV * h,
                                      color: RkColors.expense),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        // label bulan
        Padding(
          padding: const EdgeInsets.only(left: 42, top: 4),
          child: Row(
            children: [
              for (final x in months)
                Expanded(
                  child: Text(bulanSg[x.$1 - 1][0],
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 9, color: p.inkSoft)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Legend(color: RkColors.income, label: 'Pemasukan'),
            const SizedBox(width: 16),
            _Legend(color: RkColors.expense, label: 'Pengeluaran'),
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  final double height;
  final Color color;
  const _Bar({required this.height, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 6,
      height: height.clamp(0, 130).toDouble(),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 13, color: p.ink)),
      ],
    );
  }
}

class _FlowRow extends StatelessWidget {
  final String label;
  final int val, max;
  final Color color;
  const _FlowRow(
      {required this.label,
      required this.val,
      required this.max,
      required this.color});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(3)),
                  ),
                  const SizedBox(width: 6),
                  Text(label,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                ],
              ),
              Text(rupiah(val),
                  style: TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 15, color: color)),
            ],
          ),
          const SizedBox(height: 5),
          RkProgress(value: val / max, color: color, height: 10),
        ],
      ),
    );
  }
}

class _CatBar extends StatelessWidget {
  final TxCategory cat;
  final int val, total;
  const _CatBar({required this.cat, required this.val, required this.total});
  @override
  Widget build(BuildContext context) {
    final col = Color(cat.color);
    final pct = val / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                        color: col, borderRadius: BorderRadius.circular(3)),
                  ),
                  const SizedBox(width: 6),
                  Text(cat.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 14)),
                ],
              ),
              Text(rupiah(val),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 4),
          RkProgress(value: pct.toDouble(), color: col, height: 8),
        ],
      ),
    );
  }
}

class _MonthGrid extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  const _MonthGrid({required this.selected, required this.onSelect});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.1,
      children: [
        for (var i = 1; i <= 12; i++)
          GestureDetector(
            onTap: () => onSelect(i),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected == i
                    ? RkColors.gold.withOpacity(0.14)
                    : p.card,
                border: Border.all(
                    color: selected == i ? RkColors.gold : p.line),
                borderRadius: BorderRadius.circular(RkRadius.sm),
              ),
              child: Text(bulanSg[i - 1],
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: selected == i ? RkColors.goldDark : p.inkSoft)),
            ),
          ),
      ],
    );
  }
}

class _PillTabs2 extends StatelessWidget {
  final List<String> labels;
  final int current;
  final ValueChanged<int> onTap;
  const _PillTabs2(
      {required this.labels, required this.current, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: p.surfaceHigh,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(RkRadius.md),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: GestureDetector(
                onTap: () => onTap(i),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    color: i == current ? p.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(RkRadius.sm),
                    boxShadow: i == current ? rkShadow(p.brightness) : null,
                  ),
                  child: Text(labels[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: i == current ? p.ink : p.inkSoft)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
