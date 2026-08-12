import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';

/// Navigasi periode (◀ label ▶ + tombol Kini). Dipakai di Beranda & Anggaran.
class PeriodNav extends StatelessWidget {
  final String label;
  final bool isNow;
  final VoidCallback onPrev, onNext, onNow;
  const PeriodNav({
    super.key,
    required this.label,
    required this.isNow,
    required this.onPrev,
    required this.onNext,
    required this.onNow,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    Widget arrow(IconData ic, VoidCallback fn) => GestureDetector(
          onTap: fn,
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: p.surfaceHigh,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(ic, size: 20, color: p.ink),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: p.card,
        border: Border.all(color: p.line),
        borderRadius: BorderRadius.circular(RkRadius.md),
        boxShadow: rkShadow(p.brightness),
      ),
      child: Row(
        children: [
          arrow(Icons.chevron_left, onPrev),
          Expanded(
            child: Column(
              children: [
                Text('Periode',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: p.ink)),
                const SizedBox(height: 2),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: p.inkSoft)),
              ],
            ),
          ),
          if (!isNow)
            GestureDetector(
              onTap: onNow,
              child: Container(
                margin: const EdgeInsets.only(right: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: RkColors.gold,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text('Kini',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12)),
              ),
            ),
          arrow(Icons.chevron_right, onNext),
        ],
      ),
    );
  }
}
