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
import '../widgets/glyphs.dart';
import '../widgets/period_nav.dart';
import '../logic/nav.dart';
import 'splash.dart';
import 'shell.dart';
import 'goals.dart';
import 'report.dart';
import 'together.dart';
import 'trips.dart';
import 'assistant.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0; // 0 Ringkasan, 1 Hari ini, 2 Minggu ini
  int _pOff = 0; // offset periode

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final account = ref.watch(activeAccountProvider)!;
    final calc = s.calc;
    final today = finToday();

    final nowPer = calc.periodOf(today);
    final cur = shiftPeriod(nowPer.y, nowPer.m, _pOff);
    final year = cur.y, month = cur.m;
    final isNow = _pOff == 0;
    final budget = s.monthlyBudget[periodKey(year, month)] ?? 4000000;

    final reminderCount =
        buildReminders(s.events, s.maintenance, today).length;

    final hour = today.hour;
    final salam = hour < 11
        ? 'Selamat pagi'
        : hour < 15
            ? 'Selamat siang'
            : hour < 19
                ? 'Selamat sore'
                : 'Selamat malam';

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 100),
      children: [
        // header
        Row(
          children: [
            const BrandMark(size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RumahKita',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: p.ink)),
                  const Text('Rumah yang Hangat, Hati yang Dekat',
                      style: TextStyle(
                          color: RkColors.gold,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          fontSize: 11)),
                ],
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(Icons.notifications_outlined, size: 22, color: p.ink),
                if (reminderCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      constraints:
                          const BoxConstraints(minWidth: 15, minHeight: 15),
                      decoration: BoxDecoration(
                        color: RkColors.maroon,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        reminderCount > 9 ? '9+' : '$reminderCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        // greeting
        Text('$salam, ${account.name}',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: p.ink)),
        const SizedBox(height: 2),
        Text('Semoga hari ini menenangkan.',
            style: TextStyle(color: p.inkSoft)),
        const SizedBox(height: 16),
        // weather / cover card
        _CoverCard(location: s.settings.homeLocation),
        const SizedBox(height: 18),
        // quick grid
        _QuickGrid(onNavigate: _handleQuick),
        const SizedBox(height: 18),
        // pill tabs
        _PillTabs(
          labels: const ['Ringkasan', 'Hari ini', 'Minggu ini'],
          current: _tab,
          onTap: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 16),
        if (_tab == 0)
          _Summary(
            calc: calc,
            year: year,
            month: month,
            isNow: isNow,
            budget: budget,
            today: today,
            onPrev: () => setState(() => _pOff--),
            onNext: () => setState(() => _pOff++),
            onNow: () => setState(() => _pOff = 0),
            transactions: s.transactions,
          )
        else
          _PeriodView(
            scope: _tab == 1 ? 'day' : 'week',
            calc: calc,
            state: s,
            today: today,
          ),
      ],
    );
  }

  void _handleQuick(String key) {
    switch (key) {
      case 'anggaran':
        ref.read(shellTabProvider.notifier).state = 1;
        break;
      case 'kalender':
        ref.read(scheduleSubProvider.notifier).state = 0;
        ref.read(shellTabProvider.notifier).state = 2;
        break;
      case 'maintenance':
        ref.read(scheduleSubProvider.notifier).state = 1;
        ref.read(shellTabProvider.notifier).state = 2;
        break;
      case 'goal':
        pushOverlay(context, const GoalScreen());
        break;
      case 'report':
        pushOverlay(context, const ReportScreen());
        break;
      case 'together':
        pushOverlay(context, const TogetherScreen());
        break;
      case 'trip':
        pushOverlay(context, const TripScreen());
        break;
      case 'ai':
        pushOverlay(context, const AssistantScreen());
        break;
    }
  }
}

// ---- Cover / weather card ----
class _CoverCard extends StatelessWidget {
  final String location;
  const _CoverCard({required this.location});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [RkColors.teal, RkColors.sage],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 16,
            bottom: 14,
            child: Row(
              children: [
                const Icon(Icons.location_on_outlined,
                    size: 15, color: Colors.white70),
                const SizedBox(width: 4),
                Text(location.isEmpty ? 'Atur lokasi' : location,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Quick grid ----
class _QuickGrid extends StatelessWidget {
  final void Function(String key) onNavigate;
  const _QuickGrid({required this.onNavigate});

  static const _items = [
    ('wallet', 'Anggaran', RkColors.gold, 'anggaran'),
    ('calendar', 'Kalender', RkColors.teal, 'kalender'),
    ('build', 'Maintenance', RkColors.clay, 'maintenance'),
    ('savings', 'Goal', RkColors.income, 'goal'),
    ('book', 'Jurnal Keluarga', RkColors.sage, 'together'),
    ('location', 'Traveling', RkColors.clay, 'trip'),
    ('trending', 'Laporan', RkColors.teal, 'report'),
    ('sparkle', 'AI Asisten', RkColors.sage, 'ai'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 6,
      childAspectRatio: 0.78,
      children: [
        for (final it in _items)
          GestureDetector(
            onTap: () => onNavigate(it.$4),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: it.$3,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: it.$1 == 'savings'
                      ? const RkCoinGlyph(size: 26, color: Colors.white)
                      : Icon(rkIcon(it.$1), size: 26, color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(it.$2,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        color: p.ink)),
              ],
            ),
          ),
      ],
    );
  }
}

// ---- Pill tabs ----
class _PillTabs extends StatelessWidget {
  final List<String> labels;
  final int current;
  final ValueChanged<int> onTap;
  const _PillTabs(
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

// ---- Ringkasan (Summary) ----
class _Summary extends StatelessWidget {
  final FinanceLogic calc;
  final int year, month, budget;
  final bool isNow;
  final DateTime today;
  final VoidCallback onPrev, onNext, onNow;
  final List<Tx> transactions;
  const _Summary({
    required this.calc,
    required this.year,
    required this.month,
    required this.isNow,
    required this.budget,
    required this.today,
    required this.onPrev,
    required this.onNext,
    required this.onNow,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final pemasukan = calc.totalIncome(year, month);
    final pengeluaran = calc.totalExpense(year, month);
    final saldo = pemasukan - pengeluaran;
    final kum = calc.kumulatif();
    final recent = [...transactions.where((t) => t.tripId == null)]
      ..sort((a, b) => b.date.compareTo(a.date));
    final top3 = recent.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PeriodNav(
          label: calc.periodLabel(year, month),
          isNow: isNow,
          onPrev: onPrev,
          onNext: onNext,
          onNow: onNow,
        ),
        const SizedBox(height: 12),
        RkCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(isNow ? 'Saldo periode ini' : 'Saldo periode',
                      style: TextStyle(color: p.inkSoft)),
                  RkChip(
                    label: '${bulanSg[month - 1]} $year',
                    color: RkColors.teal,
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(calc.periodLabel(year, month),
                  style: TextStyle(fontSize: 11, color: p.inkSoft)),
              const SizedBox(height: 6),
              Text(rupiah(saldo),
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: saldo >= 0 ? p.ink : RkColors.expense)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _MiniStat(
                    label: 'Pemasukan',
                    value: rupiah(pemasukan),
                    color: RkColors.income)),
            const SizedBox(width: 12),
            Expanded(
                child: _MiniStat(
                    label: 'Pengeluaran',
                    value: rupiah(pengeluaran),
                    color: RkColors.clay)),
          ],
        ),
        const SizedBox(height: 12),
        _CukupCard(
          calc: calc,
          year: year,
          month: month,
          budget: budget,
          today: today,
        ),
        const SizedBox(height: 12),
        RkCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Kumulatif semua waktu',
                  style: TextStyle(color: p.inkSoft)),
              Text('${kum >= 0 ? '+' : ''}${rupiah(kum)}',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: kum >= 0 ? RkColors.income : RkColors.maroon)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Transaksi terbaru',
                style: TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 16, color: p.ink)),
          ],
        ),
        const SizedBox(height: 8),
        for (final tx in top3)
          RecentTxTile(tx: tx, cat: calc.catById(tx.categoryId)),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _MiniStat(
      {required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Container(
      padding: const EdgeInsets.all(16),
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
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 16, color: p.ink)),
        ],
      ),
    );
  }
}


/// Kartu "Cukup ~X hari".
class _CukupCard extends StatefulWidget {
  final FinanceLogic calc;
  final int year, month, budget;
  final DateTime today;
  const _CukupCard({
    required this.calc,
    required this.year,
    required this.month,
    required this.budget,
    required this.today,
  });
  @override
  State<_CukupCard> createState() => _CukupCardState();
}

class _CukupCardState extends State<_CukupCard> {
  int? _manual;

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final r = widget.calc.cukupHari(
      year: widget.year,
      month: widget.month,
      budgetBelanja: widget.budget,
      today: widget.today,
      lajuManual: _manual,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: RkColors.gold.withOpacity(0.35)),
        boxShadow: rkShadow(p.brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: RkColors.gold.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.hourglass_empty,
                    size: 18, color: RkColors.goldDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: p.ink),
                    children: [
                      const TextSpan(text: 'Cukup '),
                      TextSpan(
                        text: '~${r.cukupHari} hari',
                        style: const TextStyle(
                            color: RkColors.goldDark,
                            fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                  _manual == null
                      ? 'avg ${rupiah(r.avgHarian)}/hari'
                      : 'simulasi ${rupiah(r.laju)}/hari',
                  style: TextStyle(fontSize: 12, color: p.inkSoft)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Bertahan sampai ${tanggal(r.tanggalHabis)}',
              style: TextStyle(fontSize: 14, color: p.ink)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in r.dailyCategories)
                RkChip(
                  label: c.name,
                  color: Color(c.color),
                  icon: rkIcon(c.icon),
                ),
            ],
          ),
          Divider(height: 28, color: p.line),
          Text('Simulasi pengeluaran / hari',
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: p.inkSoft)),
          const SizedBox(height: 8),
          MoneyInput(
            value: _manual ?? 0,
            hint: angka(r.avgHarian),
            onChanged: (v) => setState(() => _manual = v > 0 ? v : null),
          ),
          const SizedBox(height: 6),
          Text('Kosongkan untuk memakai rata-rata harian otomatis.',
              style: TextStyle(fontSize: 12, color: p.inkSoft)),
        ],
      ),
    );
  }
}

/// Baris transaksi (dipakai di beberapa layar).
class RecentTxTile extends StatelessWidget {
  final Tx tx;
  final TxCategory? cat;
  final VoidCallback? onTap;
  final bool isTravel;
  const RecentTxTile(
      {super.key,
      required this.tx,
      this.cat,
      this.onTap,
      this.isTravel = false});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final isIncome = cat?.type == TxType.income;
    final col = cat != null ? Color(cat!.color) : p.inkSoft;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RkCard(
        padding: const EdgeInsets.all(12),
        onTap: onTap,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: col.withOpacity(0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  Icon(rkIcon(cat?.icon ?? 'wallet'), size: 20, color: col),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tx.note.isEmpty ? (cat?.name ?? '-') : tx.note,
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: p.ink)),
                  const SizedBox(height: 2),
                  Text('${cat?.name ?? ''} · ${tanggal(tx.date)}',
                      style: TextStyle(fontSize: 12, color: p.inkSoft)),
                  if (isTravel)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          RkChip(label: 'Travel', color: RkColors.clay),
                          const SizedBox(width: 6),
                          Text('tak dihitung',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: p.inkSoft)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            Text('${isIncome ? '+' : '−'}${rupiah(tx.amount)}',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: isIncome ? RkColors.income : RkColors.expense)),
          ],
        ),
      ),
    );
  }
}

/// Empty state.
class EmptyTab extends StatelessWidget {
  final String title, body;
  const EmptyTab({super.key, required this.title, required this.body});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(Icons.inbox_outlined, size: 46, color: p.inkSoft),
          const SizedBox(height: 12),
          Text(title,
              style:
                  TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(height: 4),
          Text(body,
              textAlign: TextAlign.center,
              style: TextStyle(color: p.inkSoft, fontSize: 14)),
        ],
      ),
    );
  }
}

/// Tampilan Hari ini / Minggu ini.
class _PeriodView extends ConsumerWidget {
  final String scope;
  final FinanceLogic calc;
  final AppState state;
  final DateTime today;
  const _PeriodView({
    required this.scope,
    required this.calc,
    required this.state,
    required this.today,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final a = scope == 'day'
        ? DateTime(today.year, today.month, today.day)
        : startOfWeek(today);
    final b = scope == 'day'
        ? DateTime(today.year, today.month, today.day)
        : endOfWeek(today);

    // tasks
    final tasks = <_Task>[];
    for (final e in state.events) {
      if (inRange(e.date, a, b)) {
        tasks.add(_Task('event', e.id, e.title, e.date, e.done, RkColors.teal,
            'calendar', e.biaya > 0));
      }
    }
    for (final m in state.maintenance) {
      final due = nextDue(m);
      if (due != null && inRange(due, a, b)) {
        tasks.add(_Task('maint', m.id, m.name, due, m.done, RkColors.clay,
            'build', m.biaya > 0));
      }
    }
    tasks.sort((x, y) {
      final d = (x.done ? 1 : 0) - (y.done ? 1 : 0);
      if (d != 0) return d;
      return x.date.compareTo(y.date);
    });

    final txs = state.transactions
        .where((t) => t.tripId == null && inRange(t.date, a, b))
        .toList()
      ..sort((x, y) => y.date.compareTo(x.date));

    int masuk = 0, keluar = 0;
    for (final t in txs) {
      if (calc.isIncome(t)) masuk += t.amount;
      if (calc.isExpense(t)) keluar += t.amount;
    }

    final rangeLabel = scope == 'day'
        ? tanggalPanjang(a)
        : '${a.day} ${bulanSg[a.month - 1]} – ${b.day} ${bulanSg[b.month - 1]} ${b.year}';

    final store = ref.read(storeProvider.notifier);
    final empty = tasks.isEmpty && txs.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(rangeLabel,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: p.inkSoft)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
                child: _MiniStat(
                    label: 'Pemasukan',
                    value: rupiah(masuk),
                    color: RkColors.income)),
            const SizedBox(width: 12),
            Expanded(
                child: _MiniStat(
                    label: 'Pengeluaran',
                    value: rupiah(keluar),
                    color: RkColors.clay)),
          ],
        ),
        const SizedBox(height: 14),
        if (empty)
          EmptyTab(
            title: scope == 'day'
                ? 'Belum ada aktivitas hari ini'
                : 'Belum ada aktivitas minggu ini',
            body: 'Catat transaksi, jadwal, atau reminder untuk mengisinya.',
          ),
        if (tasks.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Text(
                'Task (${tasks.where((t) => !t.done).length} belum selesai)',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: p.ink)),
          ),
          for (final t in tasks)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: RkCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    RkCheck(
                      on: t.done,
                      size: 20,
                      onChanged: (_) {
                        if (t.kind == 'event') {
                          store.toggleEventDone(t.id);
                        } else {
                          store.completeMaintenance(t.id);
                        }
                      },
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: t.color.withOpacity(0.13),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child:
                          Icon(rkIcon(t.icon), size: 17, color: t.color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.title,
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  decoration: t.done
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: t.done ? p.inkSoft : p.ink)),
                          Text(tanggal(t.date),
                              style: TextStyle(
                                  fontSize: 12, color: p.inkSoft)),
                        ],
                      ),
                    ),
                    if (t.toMatrix)
                      RkChip(label: '→ Matrix', color: RkColors.goldDark),
                  ],
                ),
              ),
            ),
        ],
        if (txs.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text('Transaksi',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: p.ink)),
          ),
          for (final tx in txs)
            RecentTxTile(tx: tx, cat: calc.catById(tx.categoryId)),
        ],
      ],
    );
  }
}

class _Task {
  final String kind, id, title, icon;
  final DateTime date;
  final bool done;
  final Color color;
  final bool toMatrix;
  _Task(this.kind, this.id, this.title, this.date, this.done, this.color,
      this.icon, this.toMatrix);
}
