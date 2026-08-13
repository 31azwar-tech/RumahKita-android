import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/ai_router.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import 'goals.dart' show OverlayHeader;

/// AI Asisten — antarmuka chat berbasis aturan (offline, function-calling).
/// Membaca ringkasan data lalu menjawab pertanyaan bebas (mirror PWA).
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});
  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _ChatMsg {
  final bool me;
  final String text;
  final List<String> chips;
  const _ChatMsg({required this.me, required this.text, this.chips = const []});
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_ChatMsg> _msgs = [
    const _ChatMsg(
      me: false,
      text:
          'Halo! Aku asisten RumahKita 🌿\nAku bisa membaca & menghitung datamu — bukan cuma preset. Tanya bebas, sebut periodenya bila perlu. Data tetap privat.',
      chips: [
        'Saldo saya',
        'Kategori terbesar',
        'Ada tagihan?',
        'Hari tanpa pengeluaran'
      ],
    ),
  ];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? text]) {
    final q = (text ?? _input.text).trim();
    if (q.isEmpty) return;
    final ans = aiRoute(q, ref.read(storeProvider));
    setState(() {
      _msgs.add(_ChatMsg(me: true, text: q));
      _msgs.add(_ChatMsg(me: false, text: ans.text, chips: ans.chips));
      _input.clear();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            const OverlayHeader(title: 'AI Asisten'),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome_outlined,
                      size: 13, color: RkColors.gold),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                        'Pratinjau offline · privasi terjaga (hanya ringkasan yang dibaca)',
                        style: TextStyle(fontSize: 11, color: p.inkSoft)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
                itemCount: _msgs.length,
                itemBuilder: (ctx, i) => _Bubble(msg: _msgs[i], onChip: _send),
              ),
            ),
            _InputBar(controller: _input, onSend: () => _send()),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final _ChatMsg msg;
  final ValueChanged<String> onChip;
  const _Bubble({required this.msg, required this.onChip});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    if (msg.me) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10, left: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: RkColors.teal,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(16),
              bottomRight: Radius.circular(4),
            ),
          ),
          child: Text(msg.text,
              style: const TextStyle(color: Colors.white, height: 1.4)),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(
                  color: RkColors.gold.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(Icons.auto_awesome_outlined,
                    size: 16, color: RkColors.goldDark),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  decoration: BoxDecoration(
                    color: p.card,
                    border: Border.all(color: p.line),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(4),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                  ),
                  child: Text(msg.text,
                      style: TextStyle(color: p.ink, height: 1.5)),
                ),
              ),
            ],
          ),
          if (msg.chips.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 38),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in msg.chips)
                    GestureDetector(
                      onTap: () => onChip(c),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: RkColors.gold.withOpacity(0.10),
                          border: Border.all(
                              color: RkColors.gold.withOpacity(0.55)),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(c,
                            style: const TextStyle(
                                color: RkColors.goldDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  const _InputBar({required this.controller, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Container(
      padding: EdgeInsets.only(
          left: 14,
          right: 14,
          top: 8,
          bottom: 8 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              onSubmitted: (_) => onSend(),
              textInputAction: TextInputAction.send,
              style: TextStyle(color: p.ink),
              decoration: InputDecoration(
                hintText: 'mis. "Juni, tagihan terbesar?"',
                hintStyle: TextStyle(color: p.inkSoft),
                filled: true,
                fillColor: p.surface,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide(color: p.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: BorderSide(color: p.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(999),
                  borderSide: const BorderSide(color: RkColors.gold, width: 1.4),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onSend,
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: RkColors.gold,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_forward,
                  color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}
