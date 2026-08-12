import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../data/seed.dart' show reflectionBank;
import '../logic/today.dart';
import '../models/settings.dart';
import '../models/together.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/pickers.dart';
import 'goals.dart' show OverlayHeader;
import 'home.dart' show EmptyTab;

class TogetherScreen extends ConsumerStatefulWidget {
  const TogetherScreen({super.key});
  @override
  ConsumerState<TogetherScreen> createState() => _TogetherScreenState();
}

class _TogetherScreenState extends ConsumerState<TogetherScreen> {
  int _sub = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            const OverlayHeader(title: 'Kebersamaan'),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
              child: _SegTeal(
                labels: const ['Jurnal', 'Berdua', 'Percakapan'],
                current: _sub,
                onTap: (i) => setState(() => _sub = i),
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _sub,
                children: const [
                  _JournalSub(),
                  _ReflectionSub(),
                  _ConversationSub(),
                ],
              ),
            ),
          ],
        ),
      ),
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
                  color: i == current ? RkColors.teal : Colors.transparent,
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

// ---- Jurnal ----
class _JournalSub extends ConsumerWidget {
  const _JournalSub();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final entries = [...s.journal]..sort((a, b) => b.date.compareTo(a.date));
    final total = s.journal.length;
    final moodAvg =
        total > 0 ? s.journal.fold(0, (a, j) => a + j.mood) / total : 3.0;
    final moodIdx = moodAvg.round().clamp(0, kMoods.length - 1);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 40),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [p.card, p.surfaceHigh],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: p.line),
            borderRadius: BorderRadius.circular(RkRadius.lg),
            boxShadow: rkShadow(p.brightness),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Jurnal Keluarga',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      color: p.ink)),
              Text('Momen, suasana hati, dan rasa syukur harian.',
                  style: TextStyle(fontSize: 13, color: p.inkSoft)),
              const SizedBox(height: 12),
              Row(
                children: [
                  _MiniStat(value: '$total', label: 'catatan'),
                  const SizedBox(width: 20),
                  _MiniStat(value: kMoods[moodIdx], label: 'mood rata²'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        RkButton(
          label: 'Tulis jurnal hari ini',
          icon: Icons.add,
          color: RkColors.maroon,
          onTap: () => showRkSheet(context, const JournalSheet()),
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 13),
        ),
        const SizedBox(height: 14),
        if (entries.isEmpty)
          const EmptyTab(
            title: 'Tidak ada jurnal',
            body: 'Mulai tuliskan momen keluarga pertamamu.',
          ),
        for (final j in entries) _JournalCard(entry: j),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String value, label;
  const _MiniStat({required this.value, required this.label});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.w800, fontSize: 19, color: p.ink)),
        Text(label, style: TextStyle(fontSize: 11, color: p.inkSoft)),
      ],
    );
  }
}

class _JournalCard extends ConsumerWidget {
  final JournalEntry entry;
  const _JournalCard({required this.entry});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final accent = entry.by == 'azwar' ? RkColors.teal : RkColors.maroon;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: p.card,
          border: Border(left: BorderSide(color: accent, width: 4)),
          borderRadius: BorderRadius.circular(RkRadius.lg),
          boxShadow: rkShadow(p.brightness),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: p.surfaceHigh,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Text(kMoods[entry.mood],
                      style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.title,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: p.ink)),
                      Text(
                          '${tanggalPanjang(entry.date)} · ${accountByKey(entry.by).name}',
                          style:
                              TextStyle(fontSize: 12, color: p.inkSoft)),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    ref.read(storeProvider.notifier).deleteJournal(entry.id);
                    rkToast(context, 'Jurnal dihapus');
                  },
                  child: Icon(Icons.delete_outline,
                      size: 18, color: p.inkSoft),
                ),
              ],
            ),
            if (entry.body.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(entry.body,
                  style: TextStyle(
                      fontSize: 14, height: 1.55, color: p.ink)),
            ],
            if (entry.gratitude.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: RkColors.gold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome_outlined,
                        size: 16, color: RkColors.goldDark),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('Syukur: ${entry.gratitude}',
                          style: const TextStyle(
                              fontSize: 13,
                              color: RkColors.goldDark,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---- Berdua (Reflection) ----
class _ReflectionSub extends ConsumerWidget {
  const _ReflectionSub();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final refl = [...s.reflections]..sort((a, b) => b.date.compareTo(a.date));
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 40),
      children: [
        RkButton(
          label: 'Pertanyaan refleksi baru',
          icon: Icons.add,
          color: RkColors.teal,
          onTap: () {
            final prompt =
                reflectionBank[Random().nextInt(reflectionBank.length)];
            ref.read(storeProvider.notifier).addReflection(Reflection(
                  id: newId('r'),
                  date: finToday(),
                  prompt: prompt,
                ));
          },
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 13),
        ),
        const SizedBox(height: 14),
        if (refl.isEmpty)
          const EmptyTab(
              title: 'Belum ada refleksi',
              body: 'Tambahkan pertanyaan untuk dijawab berdua.'),
        for (final r in refl) _ReflectionCard(refl: r),
      ],
    );
  }
}

class _ReflectionCard extends ConsumerWidget {
  final Reflection refl;
  const _ReflectionCard({required this.refl});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final bothAnswered =
        refl.aAzwar.isNotEmpty && refl.aDewi.isNotEmpty;
    final show = refl.revealed || bothAnswered;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: RkCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.chat_bubble_outline,
                    size: 18, color: RkColors.teal),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(refl.prompt,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: p.ink)),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(left: 26, top: 2),
              child: Text(tanggal(refl.date),
                  style: TextStyle(fontSize: 11, color: p.inkSoft)),
            ),
            const SizedBox(height: 12),
            for (final acc in kAccounts)
              _AnswerBox(
                account: acc,
                answer: acc.key == 'azwar' ? refl.aAzwar : refl.aDewi,
                show: show,
                onTap: () => _answer(context, ref, acc),
              ),
          ],
        ),
      ),
    );
  }

  void _answer(BuildContext context, WidgetRef ref, Account acc) {
    final ctl = TextEditingController(
        text: acc.key == 'azwar' ? refl.aAzwar : refl.aDewi);
    showRkSheet(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetHeader(title: 'Jawaban ${acc.name}'),
          Text(refl.prompt,
              style: TextStyle(
                  fontWeight: FontWeight.w600, color: context.rk.ink)),
          const SizedBox(height: 12),
          RkField(
              controller: ctl, hint: 'Tulis jawabanmu…', maxLines: 4),
          const SizedBox(height: 16),
          RkButton(
            label: 'Simpan',
            color: RkColors.teal,
            fullWidth: true,
            padding: const EdgeInsets.symmetric(vertical: 14),
            onTap: () {
              final updated = Reflection(
                id: refl.id,
                date: refl.date,
                prompt: refl.prompt,
                aAzwar: acc.key == 'azwar' ? ctl.text : refl.aAzwar,
                aDewi: acc.key == 'dewi' ? ctl.text : refl.aDewi,
                revealed: refl.revealed,
              );
              ref.read(storeProvider.notifier).updateReflection(updated);
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _AnswerBox extends StatelessWidget {
  final Account account;
  final String answer;
  final bool show;
  final VoidCallback onTap;
  const _AnswerBox(
      {required this.account,
      required this.answer,
      required this.show,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final accent = Color(account.accent);
    final has = answer.isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: accent.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(account.name,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: accent)),
            const SizedBox(height: 3),
            Text(
              !has
                  ? 'Belum dijawab — ketuk untuk mengisi'
                  : show
                      ? answer
                      : '••••• (tersembunyi sampai keduanya menjawab)',
              style: TextStyle(
                  fontSize: 13,
                  color: has && show ? p.ink : p.inkSoft,
                  fontStyle: has && !show ? FontStyle.italic : null),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Percakapan ----
class _ConversationSub extends StatefulWidget {
  const _ConversationSub();
  @override
  State<_ConversationSub> createState() => _ConversationSubState();
}

class _ConversationSubState extends State<_ConversationSub> {
  late String _current;
  @override
  void initState() {
    super.initState();
    _current = reflectionBank[Random().nextInt(reflectionBank.length)];
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [RkColors.teal, RkColors.sage],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(RkRadius.lg),
                boxShadow: rkShadow(p.brightness),
              ),
              child: Column(
                children: [
                  const Icon(Icons.chat_bubble_outline,
                      size: 40, color: Colors.white70),
                  const SizedBox(height: 16),
                  Text(_current,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.4)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            RkButton(
              label: 'Kartu berikutnya',
              icon: Icons.casino_outlined,
              color: RkColors.gold,
              onTap: () => setState(() => _current = reflectionBank[
                  Random().nextInt(reflectionBank.length)]),
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ---- Journal sheet ----
class JournalSheet extends ConsumerStatefulWidget {
  const JournalSheet({super.key});
  @override
  ConsumerState<JournalSheet> createState() => _JournalSheetState();
}

class _JournalSheetState extends ConsumerState<JournalSheet> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  final _grat = TextEditingController();
  int _mood = 3;
  late String _by;

  @override
  void initState() {
    super.initState();
    _by = ref.read(activeAccountProvider)!.key;
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _grat.dispose();
    super.dispose();
  }

  void _save() {
    if (_title.text.isEmpty) {
      rkToast(context, 'Judul belum diisi');
      return;
    }
    ref.read(storeProvider.notifier).addJournal(JournalEntry(
          id: newId('j'),
          date: finToday(),
          mood: _mood,
          title: _title.text,
          body: _body.text,
          by: _by,
          gratitude: _grat.text,
        ));
    Navigator.pop(context);
    rkToast(context, 'Jurnal tersimpan');
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SheetHeader(title: 'Tulis Jurnal'),
        const FieldLabel('Suasana hati'),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < kMoods.length; i++)
              GestureDetector(
                onTap: () => setState(() => _mood = i),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _mood == i
                        ? RkColors.gold.withOpacity(0.16)
                        : p.surface,
                    border: Border.all(
                        color: _mood == i ? RkColors.gold : p.line),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(kMoods[i],
                      style: const TextStyle(fontSize: 22)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        const FieldLabel('Judul'),
        RkField(controller: _title, hint: 'mis. Hari yang hangat'),
        const SizedBox(height: 14),
        const FieldLabel('Cerita'),
        RkField(controller: _body, hint: 'Tuliskan momenmu…', maxLines: 4),
        const SizedBox(height: 14),
        const FieldLabel('Rasa syukur (opsional)'),
        RkField(controller: _grat, hint: 'mis. Kopi sore berdua'),
        const SizedBox(height: 14),
        const FieldLabel('Ditulis oleh'),
        AccountToggle(value: _by, onChanged: (v) => setState(() => _by = v)),
        const SizedBox(height: 18),
        RkButton(
          label: 'Simpan',
          color: RkColors.maroon,
          onTap: _save,
          fullWidth: true,
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
