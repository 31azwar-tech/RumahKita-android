import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../models/finance.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/pickers.dart';

/// Header untuk layar overlay (tombol back + judul + aksi).
class OverlayHeader extends StatelessWidget {
  final String title;
  final Widget? action;
  const OverlayHeader({super.key, required this.title, this.action});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 18, 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: RkColors.teal),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(title,
                style: TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 20, color: p.ink)),
          ),
          if (action != null) action!,
        ],
      ),
    );
  }
}

class GoalScreen extends ConsumerWidget {
  const GoalScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final goals = ref.watch(storeProvider).goals;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            OverlayHeader(
              title: 'Goal Menabung',
              action: RkButton(
                label: 'Goal',
                icon: Icons.add,
                color: RkColors.income,
                onTap: () => showRkSheet(context, const GoalSheet()),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
                children: [
                  for (final g in goals) _GoalCard(goal: g),
                  if (goals.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 60),
                      child: Center(
                        child: Text('Belum ada goal.',
                            style: TextStyle(color: p.inkSoft)),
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

class _GoalCard extends ConsumerWidget {
  final Goal goal;
  const _GoalCard({required this.goal});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final progress = goal.progress;
    final remaining = (goal.target - goal.saved).clamp(0, goal.target);
    final achieved = goal.saved >= goal.target && goal.target > 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RkCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.title,
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: p.ink)),
                    if (goal.deadline != null)
                      Text('Tenggat ${tanggal(goal.deadline!)}',
                          style: TextStyle(fontSize: 12, color: p.inkSoft)),
                  ],
                ),
                if (achieved)
                  RkChip(label: 'Tercapai 🎉', color: RkColors.income)
                else
                  GestureDetector(
                    onTap: () =>
                        showRkSheet(context, GoalSheet(edit: goal)),
                    child: const Text('Edit',
                        style: TextStyle(
                            color: RkColors.teal,
                            fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            RkProgress(
              value: progress,
              color: achieved ? RkColors.income : RkColors.gold,
              height: 12,
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    style: TextStyle(fontSize: 13, color: p.ink),
                    children: [
                      TextSpan(
                          text: rupiah(goal.saved),
                          style:
                              const TextStyle(fontWeight: FontWeight.w700)),
                      TextSpan(
                          text: ' / ${rupiah(goal.target)}',
                          style: TextStyle(color: p.inkSoft)),
                    ],
                  ),
                ),
                Text('${(progress * 100).round()}%',
                    style: TextStyle(fontSize: 13, color: p.inkSoft)),
              ],
            ),
            if (!achieved) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text('Kurang ${rupiah(remaining)}',
                        style: TextStyle(fontSize: 12, color: p.inkSoft)),
                  ),
                  for (final amt in const [100000, 500000, 1000000])
                    Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: GestureDetector(
                        onTap: () {
                          final g = Goal(
                            id: goal.id,
                            title: goal.title,
                            target: goal.target,
                            saved: goal.saved + amt,
                            deadline: goal.deadline,
                          );
                          ref.read(storeProvider.notifier).updateGoal(g);
                          rkToast(context, '+${rupiah(amt)} ke ${goal.title}');
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: p.surfaceHigh,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                              '+${amt >= 1000000 ? '${amt ~/ 1000000}jt' : '${amt ~/ 1000}rb'}',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: p.ink)),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class GoalSheet extends ConsumerStatefulWidget {
  final Goal? edit;
  const GoalSheet({super.key, this.edit});
  @override
  ConsumerState<GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends ConsumerState<GoalSheet> {
  late TextEditingController _title;
  late int _target, _saved;
  DateTime? _deadline;

  @override
  void initState() {
    super.initState();
    final e = widget.edit;
    _title = TextEditingController(text: e?.title ?? '');
    _target = e?.target ?? 0;
    _saved = e?.saved ?? 0;
    _deadline = e?.deadline;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.isEmpty || _target <= 0) {
      rkToast(context, 'Lengkapi judul & target');
      return;
    }
    final store = ref.read(storeProvider.notifier);
    final g = Goal(
      id: widget.edit?.id ?? newId('g'),
      title: _title.text,
      target: _target,
      saved: _saved,
      deadline: _deadline,
    );
    if (widget.edit != null) {
      store.updateGoal(g);
    } else {
      store.addGoal(g);
    }
    Navigator.pop(context);
    rkToast(context, 'Goal disimpan');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetHeader(
          title: widget.edit != null ? 'Edit Goal' : 'Tambah Goal',
          trailing: widget.edit != null
              ? IconButton(
                  icon: const Icon(Icons.delete_outline, color: RkColors.maroon),
                  onPressed: () {
                    ref.read(storeProvider.notifier).deleteGoal(widget.edit!.id);
                    Navigator.pop(context);
                    rkToast(context, 'Goal dihapus');
                  },
                )
              : null,
        ),
        const FieldLabel('Judul'),
        RkField(controller: _title, hint: 'mis. Dana Darurat'),
        const SizedBox(height: 14),
        const FieldLabel('Target'),
        MoneyInput(value: _target, onChanged: (v) => _target = v),
        const SizedBox(height: 14),
        const FieldLabel('Sudah terkumpul'),
        MoneyInput(value: _saved, onChanged: (v) => _saved = v),
        const SizedBox(height: 14),
        const FieldLabel('Tenggat (opsional)'),
        GestureDetector(
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _deadline ?? DateTime.now(),
              firstDate: DateTime(2020),
              lastDate: DateTime(2035),
            );
            if (d != null) setState(() => _deadline = d);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            decoration: BoxDecoration(
              color: p.surface,
              border: Border.all(color: p.line),
              borderRadius: BorderRadius.circular(RkRadius.sm),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 16, color: p.inkSoft),
                const SizedBox(width: 10),
                Text(_deadline != null ? tanggal(_deadline!) : 'Pilih tanggal',
                    style: TextStyle(
                        color: _deadline != null ? p.ink : p.inkSoft,
                        fontSize: 14)),
                const Spacer(),
                if (_deadline != null)
                  GestureDetector(
                    onTap: () => setState(() => _deadline = null),
                    child: Icon(Icons.close, size: 16, color: p.inkSoft),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        RkButton(
          label: 'Simpan',
          onTap: _save,
          color: RkColors.income,
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
