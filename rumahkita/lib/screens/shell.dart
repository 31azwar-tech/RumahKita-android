import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/icons.dart';
import '../widgets/common.dart';
import '../data/store.dart';
import '../sheets/tx_sheet.dart';
import '../sheets/matrix_sheet.dart';
import 'home.dart';
import 'budget.dart';
import 'schedule.dart';
import 'matrix.dart';
import 'setting.dart';

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int _tab = 0;

  static const _tabs = [
    ('home', 'Beranda'),
    ('wallet', 'Anggaran'),
    ('calendar', 'Kalender'),
    ('grid', 'Matrix'),
    ('settings', 'Setting'),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    final body = const [
      HomeScreen(),
      BudgetScreen(),
      ScheduleScreen(),
      MatrixScreen(),
      SettingScreen(),
    ][_tab];

    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(bottom: false, child: body),
      floatingActionButton: _tab == 0 ? const _Fab() : null,
      bottomNavigationBar: _BottomNav(
        tabs: _tabs,
        current: _tab,
        onTap: (i) => setState(() => _tab = i),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final List<(String, String)> tabs;
  final int current;
  final ValueChanged<int> onTap;
  const _BottomNav(
      {required this.tabs, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Container(
      decoration: BoxDecoration(
        color: p.card,
        border: Border(top: BorderSide(color: p.line)),
      ),
      padding: EdgeInsets.only(
          top: 8, bottom: 8 + MediaQuery.of(context).padding.bottom, left: 4, right: 4),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onTap(i),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(rkIcon(tabs[i].$1),
                          size: 24,
                          color: i == current ? RkColors.gold : p.inkSoft),
                      const SizedBox(height: 3),
                      Text(tabs[i].$2,
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color:
                                  i == current ? RkColors.gold : p.inkSoft)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// FAB mekar dua aksi: Catat (transaksi) & Plan (matrix).
class _Fab extends StatefulWidget {
  const _Fab();
  @override
  State<_Fab> createState() => _FabState();
}

class _FabState extends State<_Fab> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (_open) ...[
          _MiniAction(
            label: 'Plan',
            icon: 'grid',
            color: RkColors.teal,
            onTap: () {
              setState(() => _open = false);
              showRkSheet(context, const MatrixItemSheet());
            },
          ),
          const SizedBox(height: 12),
          _MiniAction(
            label: 'Catat',
            icon: 'wallet',
            color: RkColors.goldDark,
            onTap: () {
              setState(() => _open = false);
              showRkSheet(context, const TxSheet());
            },
          ),
          const SizedBox(height: 12),
        ],
        AnimatedRotation(
          turns: _open ? 0.375 : 0,
          duration: const Duration(milliseconds: 220),
          child: FloatingActionButton(
            backgroundColor: RkColors.gold,
            onPressed: () => setState(() => _open = !_open),
            child: const Icon(Icons.add, color: Colors.white, size: 26),
          ),
        ),
      ],
    );
  }
}

class _MiniAction extends StatelessWidget {
  final String label, icon;
  final Color color;
  final VoidCallback onTap;
  const _MiniAction(
      {required this.label,
      required this.icon,
      required this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: p.card,
              border: Border.all(color: p.line),
              borderRadius: BorderRadius.circular(12),
              boxShadow: rkShadow(p.brightness),
            ),
            child: Text(label,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: p.ink)),
          ),
          const SizedBox(width: 10),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: rkShadow(p.brightness),
            ),
            child: Icon(rkIcon(icon), color: Colors.white, size: 19),
          ),
        ],
      ),
    );
  }
}

/// Helper untuk navigasi ke layar overlay (Report, Goal, Together, dst).
void pushOverlay(BuildContext context, Widget screen) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
}
