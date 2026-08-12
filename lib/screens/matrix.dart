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
import '../widgets/format.dart';
import '../sheets/matrix_sheet.dart';

class MatrixScreen extends ConsumerStatefulWidget {
  const MatrixScreen({super.key});
  @override
  ConsumerState<MatrixScreen> createState() => _MatrixScreenState();
}

class _MatrixScreenState extends ConsumerState<MatrixScreen> {
  int _selYear = finToday().year;
  int? _selMonth = finToday().month; // null = semua bulan
  bool _hideDone = false;

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final isAll = _selMonth == null;
    final thisYear = finToday().year, thisMonth = finToday().month;

    final visible = s.matrix.where((m) {
      if (_hideDone && m.done) return false;
      if (!isAll && (m.year != _selYear || m.month != _selMonth)) return false;
      return true;
    }).toList();
    final totalPlan = visible.fold(0, (a, m) => a + m.amount);

    int planForMonth(int y, int mo) => s.matrix
        .where((m) => m.year == y && m.month == mo && !(_hideDone && m.done))
        .fold(0, (a, m) => a + m.amount);

    final budgetThis = s.monthlyBudget[periodKey(thisYear, thisMonth)] ?? 0;
    final planThis = planForMonth(thisYear, thisMonth);
    final String secondLabel;
    final int budget2, plan2;
    if (isAll) {
      secondLabel = 'Semua Bulan';
      budget2 = s.monthlyBudget.values.fold(0, (a, b) => a + b);
      plan2 = s.matrix
          .where((m) => !(_hideDone && m.done))
          .fold(0, (a, m) => a + m.amount);
    } else {
      secondLabel = '${bulan[_selMonth! - 1]} $_selYear';
      budget2 = s.monthlyBudget[periodKey(_selYear, _selMonth!)] ?? 0;
      plan2 = planForMonth(_selYear, _selMonth!);
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Matrix',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: p.ink)),
                    Text('Rencana barang yang ingin dibeli',
                        style: TextStyle(color: p.inkSoft)),
                  ],
                ),
              ),
              RkButton(
                label: 'Plan',
                icon: Icons.add,
                color: RkColors.teal,
                onTap: () => showRkSheet(context, const MatrixItemSheet()),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RkCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Item',
                              style: TextStyle(
                                  fontSize: 12, color: p.inkSoft)),
                          const SizedBox(height: 2),
                          Text('${visible.length}',
                              style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink)),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 36, color: p.line),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Total Plan',
                              style: TextStyle(
                                  fontSize: 12, color: p.inkSoft)),
                          const SizedBox(height: 2),
                          Text(rupiah(totalPlan),
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _BudgetVsPlan(
                      label: '${bulanSg[thisMonth - 1]} (bulan ini)',
                      budget: budgetThis,
                      plan: planThis,
                      accent: RkColors.teal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _BudgetVsPlan(
                      label: secondLabel,
                      budget: budget2,
                      plan: plan2,
                      accent: RkColors.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // control row
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: _pickMonth,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          color: p.surface,
                          border: Border.all(color: p.line),
                          borderRadius: BorderRadius.circular(RkRadius.sm),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_outlined,
                                size: 18, color: RkColors.gold),
                            const SizedBox(width: 8),
                            Text(
                                isAll
                                    ? 'Semua Bulan'
                                    : '${bulanSg[_selMonth! - 1]} $_selYear',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: p.ink)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => setState(() => _hideDone = !_hideDone),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: _hideDone
                            ? RkColors.gold.withOpacity(0.14)
                            : p.surface,
                        border: Border.all(
                            color: _hideDone ? RkColors.gold : p.line),
                        borderRadius: BorderRadius.circular(RkRadius.sm),
                      ),
                      child: Row(
                        children: [
                          RkCheck(
                              on: _hideDone,
                              size: 18,
                              onChanged: (_) =>
                                  setState(() => _hideDone = !_hideDone)),
                          const SizedBox(width: 6),
                          Text('Selesai',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                  color: _hideDone
                                      ? RkColors.goldDark
                                      : p.inkSoft)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // quadrants
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.85,
                children: [
                  for (final entry in kQuad.entries)
                    _QuadBox(
                      label: entry.value.label,
                      color: Color(entry.value.color),
                      items: visible
                          .where((m) => m.quadrant == entry.key)
                          .toList(),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('RIWAYAT PLAN',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                          color: p.inkSoft)),
                  Text(
                      isAll
                          ? 'Semua bulan'
                          : '${bulanSg[_selMonth! - 1]} $_selYear',
                      style: TextStyle(fontSize: 11, color: p.inkSoft)),
                ],
              ),
              const SizedBox(height: 10),
              ...(() {
                final riwayat = s.matrix.where((m) {
                  if (_hideDone && m.done) return false;
                  if (!isAll &&
                      (m.year != _selYear || m.month != _selMonth)) {
                    return false;
                  }
                  return true;
                }).toList()
                  ..sort((a, b) => (b.year * 12 + b.month)
                      .compareTo(a.year * 12 + a.month));
                if (riwayat.isEmpty) {
                  return [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: Text(
                            _hideDone
                                ? 'Tidak ada plan belum selesai.'
                                : 'Belum ada plan di periode ini.',
                            style: TextStyle(color: p.inkSoft)),
                      ),
                    )
                  ];
                }
                return riwayat.map((m) => _HistoryCard(m: m)).toList();
              })(),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickMonth() async {
    final res = await showModalBottomSheet<(int?, int)>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _MonthPickerSheet(
        year: _selYear,
        month: _selMonth,
        withItems: ref
            .read(storeProvider)
            .matrix
            .map((m) => '${m.year}-${m.month}')
            .toSet(),
      ),
    );
    if (res != null) {
      setState(() {
        _selMonth = res.$1;
        if (res.$1 != null) _selYear = res.$2;
      });
    }
  }
}

class _BudgetVsPlan extends StatelessWidget {
  final String label;
  final int budget, plan;
  final Color accent;
  const _BudgetVsPlan(
      {required this.label,
      required this.budget,
      required this.plan,
      required this.accent});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final over = plan > budget && budget > 0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border.all(
            color: over ? RkColors.expense : p.line, width: over ? 1.4 : 1),
        borderRadius: BorderRadius.circular(RkRadius.lg),
        boxShadow: rkShadow(p.brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontWeight: FontWeight.w700, color: accent)),
              ),
              if (over)
                RkChip(label: '⚠ OVER', color: RkColors.expense),
            ],
          ),
          const SizedBox(height: 8),
          Text('Budget', style: TextStyle(fontSize: 11, color: p.inkSoft)),
          Text(rupiah(budget),
              style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 4),
          Text('Plan', style: TextStyle(fontSize: 11, color: p.inkSoft)),
          Text(rupiah(plan),
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: over ? RkColors.expense : p.ink)),
        ],
      ),
    );
  }
}

class _QuadBox extends ConsumerWidget {
  final String label;
  final Color color;
  final List<MatrixItem> items;
  const _QuadBox(
      {required this.label, required this.color, required this.items});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.card,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(RkRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 13)),
          const SizedBox(height: 6),
          if (items.isEmpty)
            Text('—', style: TextStyle(fontSize: 12, color: p.inkSoft))
          else
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (final m in items)
                      GestureDetector(
                        onTap: () => showRkSheet(
                            context, MatrixItemSheet(edit: m)),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 7),
                          decoration: BoxDecoration(
                            color: p.bg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              RkCheck(
                                on: m.done,
                                size: 18,
                                onChanged: (_) => ref
                                    .read(storeProvider.notifier)
                                    .toggleMatrixDone(m.id),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(m.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            decoration: m.done
                                                ? TextDecoration.lineThrough
                                                : null,
                                            color: p.ink)),
                                    Text(rupiah(m.amount),
                                        style: TextStyle(
                                            fontSize: 10.5,
                                            color: color,
                                            fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final MatrixItem m;
  const _HistoryCard({required this.m});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final quad = kQuad[m.quadrant]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RkCard(
        padding: const EdgeInsets.all(12),
        onTap: () => showRkSheet(context, MatrixItemSheet(edit: m)),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Column(
                children: [
                  Text(bulanSg[m.month - 1],
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: p.ink)),
                  Text('${m.year}',
                      style: TextStyle(fontSize: 11, color: p.inkSoft)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.title,
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: p.ink)),
                  Text(quad.label,
                      style: TextStyle(
                          fontSize: 12,
                          color: Color(quad.color),
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(rupiah(m.amount),
                    style: TextStyle(
                        fontWeight: FontWeight.w800, color: p.ink)),
                if (m.done)
                  RkChip(label: 'Selesai', color: RkColors.income),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthPickerSheet extends StatefulWidget {
  final int year;
  final int? month;
  final Set<String> withItems;
  const _MonthPickerSheet(
      {required this.year, required this.month, required this.withItems});
  @override
  State<_MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<_MonthPickerSheet> {
  late int _pickerYear;
  @override
  void initState() {
    super.initState();
    _pickerYear = widget.year;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 8,
          bottom: 18 + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(title: 'Pilih Bulan'),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                  onPressed: () => setState(() => _pickerYear--),
                  icon: Icon(Icons.chevron_left, color: p.ink)),
              Text('$_pickerYear',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: p.ink)),
              IconButton(
                  onPressed: () => setState(() => _pickerYear++),
                  icon: Icon(Icons.chevron_right, color: p.ink)),
            ],
          ),
          GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.0,
            children: [
              for (var i = 0; i < 12; i++)
                GestureDetector(
                  onTap: () => Navigator.pop(context, (i + 1, _pickerYear)),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.surface,
                      border: Border.all(color: p.line),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(bulanSg[i],
                        style: TextStyle(
                            fontWeight: FontWeight.w700, color: p.ink)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          RkButton(
            label: 'Semua Bulan',
            onTap: () => Navigator.pop(context, (null, _pickerYear)),
            fullWidth: true,
            color: RkColors.teal,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
        ],
      ),
    );
  }
}
