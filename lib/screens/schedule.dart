import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/finance_logic.dart';
import '../logic/today.dart';
import '../models/schedule.dart';
import '../logic/nav.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../sheets/schedule_sheets.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});
  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  int _sub = 0;
  bool _tookInitial = false;

  @override
  Widget build(BuildContext context) {
    // Ambil sub-tab awal sekali (mis. dari grid "Maintenance" di Beranda).
    if (!_tookInitial) {
      _tookInitial = true;
      final want = ref.read(scheduleSubProvider);
      if (want != 0) {
        _sub = want;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(scheduleSubProvider.notifier).state = 0;
        });
      }
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: _SegTeal(
            labels: const ['Kalender', 'Perawatan', 'Pengingat'],
            current: _sub,
            onTap: (i) => setState(() => _sub = i),
          ),
        ),
        if (_sub == 0)
          const _CalendarSub()
        else if (_sub == 1)
          const _MaintenanceSub()
        else
          const _ReminderSub(),
      ],
    );
  }
}

class _SegTeal extends StatelessWidget {
  final List<String> labels;
  final int current;
  final ValueChanged<int> onTap;
  const _SegTeal(
      {required this.labels, required this.current, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              child: Container(
                margin: EdgeInsets.only(right: i < labels.length - 1 ? 8 : 0),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color:
                      i == current ? RkColors.teal : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(labels[i],
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: i == current ? Colors.white : p.inkSoft)),
              ),
            ),
          ),
      ],
    );
  }
}

// ---- Kalender ----
class _CalendarSub extends ConsumerStatefulWidget {
  const _CalendarSub();
  @override
  ConsumerState<_CalendarSub> createState() => _CalendarSubState();
}

class _CalendarSubState extends ConsumerState<_CalendarSub> {
  late DateTime _cursor;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final t = todayDateOnly();
    _cursor = DateTime(t.year, t.month, 1);
    _selected = t;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final today = todayDateOnly();

    // marks per tanggal
    final marks = <String, List<Color>>{};
    void put(DateTime d, Color color) {
      final k = '${d.year}-${d.month}-${d.day}';
      (marks[k] ??= []).add(color);
    }

    EventCat? catById(String id) =>
        s.eventCats.where((c) => c.id == id).firstOrNull;

    for (final e in s.events) {
      final cat = catById(e.categoryId);
      put(e.date, cat != null ? Color(cat.color) : RkColors.sage);
    }
    for (final m in s.maintenance) {
      final due = nextDue(m);
      if (due != null) put(due, RkColors.clay);
    }
    for (final t in s.trips) {
      for (final sg in t.segments) {
        put(sg.date, RkColors.clay);
      }
    }

    final first = DateTime(_cursor.year, _cursor.month, 1);
    final startDow = first.weekday % 7; // Minggu=0
    final daysInMonth = DateTime(_cursor.year, _cursor.month + 1, 0).day;
    final cells = <DateTime?>[];
    for (var i = 0; i < startDow; i++) {
      cells.add(null);
    }
    for (var d = 1; d <= daysInMonth; d++) {
      cells.add(DateTime(_cursor.year, _cursor.month, d));
    }

    final acara = s.events.where((e) => _sameDay(e.date, _selected)).toList();
    final maintDue = s.maintenance.where((m) {
      final due = nextDue(m);
      return due != null && _sameDay(due, _selected);
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RkCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _IconBtn(
                        icon: Icons.chevron_left,
                        onTap: () => setState(() => _cursor = DateTime(
                            _cursor.year, _cursor.month - 1, 1))),
                    Text('${bulan[_cursor.month - 1]} ${_cursor.year}',
                        style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: p.ink)),
                    _IconBtn(
                        icon: Icons.chevron_right,
                        onTap: () => setState(() => _cursor = DateTime(
                            _cursor.year, _cursor.month + 1, 1))),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final h in const [
                      'M',
                      'S',
                      'S',
                      'R',
                      'K',
                      'J',
                      'S'
                    ])
                      Expanded(
                        child: Text(h,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 11,
                                color: p.inkSoft,
                                fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                GridView.count(
                  crossAxisCount: 7,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 4,
                  crossAxisSpacing: 4,
                  children: [
                    for (final d in cells)
                      if (d == null)
                        const SizedBox()
                      else
                        _CalCell(
                          day: d.day,
                          isToday: _sameDay(d, today),
                          isSelected: _sameDay(d, _selected),
                          dots: marks['${d.year}-${d.month}-${d.day}'] ?? [],
                          onTap: () => setState(() => _selected = d),
                        ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  '${_selected.day} ${bulan[_selected.month - 1]} ${_selected.year}',
                  style: TextStyle(fontWeight: FontWeight.w700, color: p.ink)),
              RkButton(
                label: '+ Acara',
                onTap: () => showRkSheet(
                    context, EventSheet(defaultDate: _selected)),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
              ),
            ],
          ),
          const SizedBox(height: 10),
          RkCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (acara.isEmpty && maintDue.isEmpty)
                  Text('Belum ada agenda.',
                      style: TextStyle(fontSize: 12, color: p.inkSoft)),
                for (final e in acara)
                  _AgendaRow(
                    done: e.done,
                    title: e.title,
                    subtitle: [
                      if (e.time != null) jam(e.time!.h, e.time!.m),
                      catById(e.categoryId)?.label ?? '',
                      if (e.recur.aktif) '🔁 tiap ${e.recur.unit}',
                    ].where((x) => x.isNotEmpty).join(' · '),
                    color: catById(e.categoryId) != null
                        ? Color(catById(e.categoryId)!.color)
                        : RkColors.sage,
                    toMatrix: e.biaya > 0,
                    onToggle: () => ref
                        .read(storeProvider.notifier)
                        .toggleEventDone(e.id),
                    onTap: () =>
                        showRkSheet(context, EventSheet(edit: e)),
                  ),
                for (final m in maintDue)
                  _AgendaRow(
                    done: m.done,
                    title: m.name,
                    subtitle: 'Perawatan',
                    color: RkColors.clay,
                    chip: 'Perawatan',
                    chipColor: RkColors.clay,
                    onToggle: () => ref
                        .read(storeProvider.notifier)
                        .completeMaintenance(m.id),
                    onTap: () =>
                        showRkSheet(context, MaintenanceSheet(edit: m)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CalCell extends StatelessWidget {
  final int day;
  final bool isToday, isSelected;
  final List<Color> dots;
  final VoidCallback onTap;
  const _CalCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.dots,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? RkColors.teal : Colors.transparent,
          border: Border.all(
              color: isToday && !isSelected
                  ? RkColors.gold
                  : Colors.transparent,
              width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$day',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? Colors.white : p.ink)),
            const SizedBox(height: 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final c in dots.take(3))
                  Container(
                    width: 5,
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : c,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AgendaRow extends StatelessWidget {
  final bool done;
  final String title, subtitle;
  final Color color;
  final bool toMatrix;
  final String? chip;
  final Color? chipColor;
  final VoidCallback onToggle;
  final VoidCallback? onTap;
  const _AgendaRow({
    required this.done,
    required this.title,
    required this.subtitle,
    required this.color,
    this.toMatrix = false,
    this.chip,
    this.chipColor,
    required this.onToggle,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: p.bg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            RkCheck(on: done, onChanged: (_) => onToggle()),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: onTap,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration:
                                done ? TextDecoration.lineThrough : null,
                            color: done ? p.inkSoft : p.ink)),
                    if (subtitle.isNotEmpty)
                      Text(subtitle,
                          style:
                              TextStyle(fontSize: 12, color: p.inkSoft)),
                  ],
                ),
              ),
            ),
            if (chip != null)
              RkChip(label: chip!, color: chipColor ?? RkColors.clay)
            else if (toMatrix)
              RkChip(label: '→ Matrix', color: RkColors.goldDark)
            else
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                    color: done ? color.withOpacity(0.4) : color,
                    shape: BoxShape.circle),
              ),
          ],
        ),
      ),
    );
  }
}

// ---- Perawatan ----
class _MaintenanceSub extends ConsumerWidget {
  const _MaintenanceSub();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final today = todayDateOnly();
    final items = [...s.maintenance]
      ..sort((a, b) =>
          dueInfo(a, today).selisih.compareTo(dueInfo(b, today).selisih));
    return Padding(
      padding: const EdgeInsets.all(16),
      child: RkCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Perawatan',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: p.ink)),
                RkButton(
                  label: '+ Item',
                  onTap: () =>
                      showRkSheet(context, const MaintenanceSheet()),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Text('Belum ada item perawatan.',
                  style: TextStyle(fontSize: 12, color: p.inkSoft)),
            for (final m in items) _MaintCard(m: m, today: today),
          ],
        ),
      ),
    );
  }
}

class _MaintCard extends ConsumerWidget {
  final Maintenance m;
  final DateTime today;
  const _MaintCard({required this.m, required this.today});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final info = dueInfo(m, today);
    final sc = Color(const {
      'manual': 0xFF8A8172,
      'lewat': 0xFFB5544E,
      'jatuhTempo': 0xFFB5713F,
      'mendatang': 0xFF7E8C6A,
    }[info.status]!);
    final subInterval = m.intervalN > 0
        ? 'Tiap ${m.intervalN} ${m.intervalUnit} · berikutnya ${info.due != null ? tanggalPanjang(info.due!) : '-'}'
        : 'Tanpa pengulangan';
    final tail = info.due == null
        ? ''
        : info.selisih < 0
            ? ' (lewat ${-info.selisih} hr)'
            : info.selisih == 0
                ? ' (hari ini)'
                : ' (${info.selisih} hr lagi)';
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration:
            BoxDecoration(color: p.bg, borderRadius: BorderRadius.circular(14)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RkCheck(
                on: m.done,
                onChanged: (_) => ref
                    .read(storeProvider.notifier)
                    .completeMaintenance(m.id)),
            const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () =>
                    showRkSheet(context, MaintenanceSheet(edit: m)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(m.name,
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: m.done
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: p.ink)),
                        RkChip(label: dueLabel[info.status]!, color: sc),
                        if (m.biaya > 0)
                          RkChip(
                              label: '→ Matrix', color: RkColors.goldDark),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('$subInterval$tail',
                        style:
                            TextStyle(fontSize: 12, color: p.inkSoft)),
                    Text('Terakhir ${tanggalPanjang(m.last)}',
                        style:
                            TextStyle(fontSize: 11, color: p.inkSoft)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            RkButton(
              label: 'Selesai',
              color: RkColors.income,
              onTap: () {
                ref.read(storeProvider.notifier).completeMaintenance(m.id);
                rkToast(context, 'Ditandai selesai — jatuh tempo digeser');
              },
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Pengingat ----
class _ReminderSub extends ConsumerWidget {
  const _ReminderSub();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final today = todayDateOnly();
    final reminders = buildReminders(s.events, s.maintenance, today);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: RkCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Pengingat',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        color: p.ink)),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: RkColors.gold,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('${reminders.length}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('Acara ≤7 hari & perawatan jatuh tempo/lewat.',
                style: TextStyle(fontSize: 12, color: p.inkSoft)),
            const SizedBox(height: 12),
            if (reminders.isEmpty)
              Text('Tidak ada pengingat. 🌿',
                  style: TextStyle(fontSize: 12, color: p.inkSoft)),
            for (final r in reminders)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _AgendaRow(
                  done: r.done,
                  title: r.judul,
                  subtitle:
                      '${r.source == 'acara' ? 'Acara' : 'Perawatan'} · ${tanggalPanjang(r.tanggal)} · ${r.selisih < 0 ? 'lewat ${-r.selisih} hr' : r.selisih == 0 ? 'hari ini' : '${r.selisih} hr lagi'}',
                  color: RkColors.gold,
                  toMatrix: r.nominal > 0,
                  onToggle: () {
                    if (r.source == 'acara') {
                      ref
                          .read(storeProvider.notifier)
                          .toggleEventDone(r.srcId);
                    } else {
                      ref
                          .read(storeProvider.notifier)
                          .completeMaintenance(r.srcId);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _IconBtn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          border: Border.all(color: p.line),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: RkColors.teal),
      ),
    );
  }
}
