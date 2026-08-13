import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/finance_logic.dart';
import '../logic/today.dart';
import '../models/finance.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';
import '../widgets/format.dart';
import '../widgets/period_nav.dart';
import '../sheets/tx_sheet.dart';
import '../sheets/category_sheet.dart';
import '../sheets/export_sheet.dart';
import 'home.dart' show RecentTxTile;
import 'shell.dart' show pushOverlay;
import 'report.dart';

class BudgetScreen extends ConsumerStatefulWidget {
  const BudgetScreen({super.key});
  @override
  ConsumerState<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends ConsumerState<BudgetScreen> {
  int _sub = 0; // 0 Transaksi, 1 Kategori
  int _pOff = 0;
  String _typeF = 'all';
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final calc = s.calc;
    final today = finToday();
    final nowPer = calc.periodOf(today);
    final cur = shiftPeriod(nowPer.y, nowPer.m, _pOff);
    final perY = cur.y, perM = cur.m;
    final isNow = _pOff == 0;

    final limit = s.settings.budgetLimits[periodKey(perY, perM)] ?? 0;
    final budgetSet = limit > 0;
    final totalPeng = calc.totalExpense(perY, perM);
    final sisa = limit - totalPeng;
    final pct = limit == 0 ? 0.0 : (totalPeng / limit).clamp(0.0, 1.0);
    final over = budgetSet && totalPeng > limit;
    final barColor =
        pct >= 1 ? RkColors.expense : (pct >= 0.8 ? RkColors.clay : RkColors.teal);

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text('Anggaran',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: p.ink)),
              ),
              _IconBtn(
                icon: Icons.trending_up,
                color: RkColors.teal,
                tooltip: 'Laporan',
                onTap: () => pushOverlay(context, const ReportScreen()),
              ),
              const SizedBox(width: 8),
              _IconBtn(
                icon: Icons.ios_share,
                color: RkColors.goldDark,
                tooltip: 'Ekspor',
                onTap: () => showRkSheet(
                    context,
                    BudgetExportSheet(year: perY, month: perM)),
              ),
              const SizedBox(width: 8),
              _SmallBtn(
                label: 'Catat',
                icon: 'plus',
                color: RkColors.goldDark,
                onTap: () => showRkSheet(context, const TxSheet()),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: PeriodNav(
            label: calc.periodLabel(perY, perM),
            isNow: isNow,
            onPrev: () => setState(() => _pOff--),
            onNext: () => setState(() => _pOff++),
            onNow: () => setState(() => _pOff = 0),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
          child: RkCard(
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pengeluaran bulan ini',
                              style: TextStyle(
                                  fontSize: 12, color: p.inkSoft)),
                          const SizedBox(height: 4),
                          Text(rupiah(totalPeng),
                              style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _editLimit(perY, perM, limit),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Text('Batas anggaran',
                                  style: TextStyle(
                                      fontSize: 12, color: p.inkSoft)),
                              const SizedBox(width: 4),
                              Icon(Icons.edit_outlined,
                                  size: 12, color: p.inkSoft),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(budgetSet ? rupiah(limit) : 'Rp 0 · atur',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: budgetSet ? p.ink : p.inkSoft)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                RkProgress(value: pct, color: barColor, height: 10),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (budgetSet)
                      RkChip(
                        label: over ? '⚠ Over anggaran' : '✓ Aman',
                        color: over ? RkColors.expense : RkColors.income,
                      )
                    else
                      Text('Batas belum diatur',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: p.inkSoft)),
                    if (budgetSet)
                      RichText(
                        text: TextSpan(
                          style:
                              TextStyle(fontSize: 12, color: p.inkSoft),
                          children: [
                            const TextSpan(text: 'Sisa: '),
                            TextSpan(
                              text: rupiah(sisa),
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: sisa < 0
                                      ? RkColors.expense
                                      : p.ink),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          child: _PillTabs2(
            labels: const ['Transaksi', 'Kategori'],
            current: _sub,
            onTap: (i) => setState(() => _sub = i),
          ),
        ),
        const SizedBox(height: 14),
        if (_sub == 0)
          _TxTab(
            calc: calc,
            transactions: s.transactions,
            typeF: _typeF,
            onTypeF: (v) => setState(() => _typeF = v),
            search: _search,
            onSearchChanged: () => setState(() {}),
          )
        else
          _CatTab(calc: calc, categories: s.categories, today: today),
      ],
    );
  }

  void _editLimit(int y, int m, int current) {
    final ctl = ValueNotifier<int>(current);
    showRkSheet(
      context,
      StatefulBuilder(builder: (ctx, setSt) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(title: 'Batas Anggaran'),
            Text('Periode ${bulan[m - 1]} $y. Batas belanja periode ini.',
                style: TextStyle(fontSize: 12, color: ctx.rk.inkSoft)),
            const SizedBox(height: 14),
            const FieldLabel('Nominal batas'),
            MoneyInput(
                value: current, onChanged: (v) => ctl.value = v),
            const SizedBox(height: 18),
            RkButton(
              label: 'Simpan',
              color: RkColors.teal,
              fullWidth: true,
              padding: const EdgeInsets.symmetric(vertical: 14),
              onTap: () {
                ref
                    .read(storeProvider.notifier)
                    .setBudgetLimit(periodKey(y, m), ctl.value);
                Navigator.pop(ctx);
                rkToast(context, 'Batas anggaran diperbarui');
              },
            ),
            const SizedBox(height: 8),
          ],
        );
      }),
    );
  }
}

// ---- Transactions tab ----
class _TxTab extends ConsumerWidget {
  final FinanceLogic calc;
  final List<Tx> transactions;
  final String typeF;
  final ValueChanged<String> onTypeF;
  final TextEditingController search;
  final VoidCallback onSearchChanged;
  const _TxTab({
    required this.calc,
    required this.transactions,
    required this.typeF,
    required this.onTypeF,
    required this.search,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final q = search.text.toLowerCase();
    var list = transactions.where((tx) {
      final cat = calc.catById(tx.categoryId);
      if (cat == null) return false;
      if (typeF == 'in' && cat.type != TxType.income) return false;
      if (typeF == 'out' && cat.type != TxType.expense) return false;
      if (q.isNotEmpty) {
        final hay = '${cat.name} ${tx.note}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PillTabs2(
            labels: const ['Semua', 'Masuk', 'Keluar'],
            current: {'all': 0, 'in': 1, 'out': 2}[typeF]!,
            onTap: (i) => onTypeF(['all', 'in', 'out'][i]),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: search,
            onChanged: (_) => onSearchChanged(),
            style: TextStyle(color: p.ink),
            decoration: InputDecoration(
              hintText: 'Cari transaksi…',
              hintStyle: TextStyle(color: p.inkSoft),
              prefixIcon: Icon(Icons.search, color: p.inkSoft, size: 20),
              filled: true,
              fillColor: p.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(RkRadius.sm),
                borderSide: BorderSide(color: p.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(RkRadius.sm),
                borderSide: BorderSide(color: p.line),
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (list.isEmpty)
            EmptyTabInline(text: 'Tidak ada transaksi.')
          else
            for (final tx in list.take(50))
              RecentTxTile(
                tx: tx,
                cat: calc.catById(tx.categoryId),
                isTravel: tx.tripId != null,
                onTap: () =>
                    showRkSheet(context, TxSheet(edit: tx)),
              ),
        ],
      ),
    );
  }
}

// ---- Categories tab ----
class _CatTab extends ConsumerWidget {
  final FinanceLogic calc;
  final List<TxCategory> categories;
  final DateTime today;
  const _CatTab(
      {required this.calc, required this.categories, required this.today});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final children = <Widget>[];
    for (final type in [TxType.expense, TxType.income]) {
      final cats = categories.where((c) => c.type == type).toList();
      children.add(Padding(
        padding: const EdgeInsets.only(top: 4, bottom: 8),
        child: Text(type == TxType.expense ? 'PENGELUARAN' : 'PEMASUKAN',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: p.inkSoft)),
      ));
      for (final c in cats) {
        final terpakai =
            calc.expenseByCategory(c.id, today.year, today.month);
        children.add(_CatCard(cat: c, terpakai: terpakai));
      }
      children.add(const SizedBox(height: 8));
    }
    children.add(GestureDetector(
      onTap: () => showRkSheet(context,
          const CategorySheet(initialType: TxType.expense)),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: RkColors.gold.withOpacity(0.10),
          border: Border.all(color: RkColors.gold, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add, size: 18, color: RkColors.goldDark),
            SizedBox(width: 8),
            Text('Tambah kategori',
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: RkColors.goldDark)),
          ],
        ),
      ),
    ));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

class _CatCard extends StatelessWidget {
  final TxCategory cat;
  final int terpakai;
  const _CatCard({required this.cat, required this.terpakai});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final col = Color(cat.color);
    final hasLimit = cat.limit > 0;
    final pct = hasLimit ? (terpakai / cat.limit).clamp(0.0, 1.0) : 0.0;
    final over = hasLimit && terpakai > cat.limit;
    final barColor =
        over ? RkColors.expense : (pct >= 0.8 ? RkColors.clay : col);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RkCard(
        padding: const EdgeInsets.all(12),
        onTap: () => showRkSheet(context, CategorySheet(edit: cat)),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: col,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(rkIcon(cat.icon), size: 20, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cat.name,
                          style: TextStyle(
                              fontWeight: FontWeight.w700, color: p.ink)),
                      if (cat.countsAsDaily)
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: RkChip(
                              label: 'Cukup ~X hari',
                              color: RkColors.goldDark),
                        ),
                    ],
                  ),
                ),
                if (cat.type == TxType.expense)
                  Text(
                      hasLimit
                          ? '${rupiah(terpakai)} / ${rupiah(cat.limit)}'
                          : rupiah(terpakai),
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: over ? RkColors.expense : p.inkSoft)),
              ],
            ),
            if (cat.type == TxType.expense && hasLimit) ...[
              const SizedBox(height: 8),
              RkProgress(value: pct, color: barColor, height: 7),
            ],
          ],
        ),
      ),
    );
  }
}

// ---- Small shared bits ----
class _SmallBtn extends StatelessWidget {
  final String label, icon;
  final Color color;
  final VoidCallback onTap;
  const _SmallBtn(
      {required this.label,
      required this.icon,
      required this.color,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return RkButton(
      label: label,
      icon: rkIcon(icon),
      color: color,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;
  const _IconBtn(
      {required this.icon,
      required this.color,
      required this.tooltip,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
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
                          fontSize: 13,
                          color: i == current ? p.ink : p.inkSoft)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class EmptyTabInline extends StatelessWidget {
  final String text;
  const EmptyTabInline({super.key, required this.text});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Center(
        child: Text(text, style: TextStyle(color: p.inkSoft)),
      ),
    );
  }
}
