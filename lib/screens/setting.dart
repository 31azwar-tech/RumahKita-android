import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../models/settings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/icons.dart';

const _appVersion = '1.0.0';

class SettingScreen extends ConsumerWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final account = ref.watch(activeAccountProvider)!;
    final settings = ref.watch(storeProvider.select((s) => s.settings));
    final partner = account.key == 'azwar'
        ? accountByKey('dewi')
        : accountByKey('azwar');
    final store = ref.read(storeProvider.notifier);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 28),
      children: [
        Text('Setting',
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.w800, color: p.ink)),
        const SizedBox(height: 16),
        // profile header
        RkCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Color(account.accent),
                child: Text(account.name[0],
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(account.name,
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 18,
                            color: p.ink)),
                    Text('${account.roleLabel} · Keluarga RumahKita',
                        style: TextStyle(fontSize: 13, color: p.inkSoft)),
                  ],
                ),
              ),
              RkChip(label: 'Aktif', color: Color(account.accent)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _Group(title: 'AKUN & KELUARGA', children: [
          _Row(
            icon: 'user',
            color: Color(account.accent),
            title: account.name,
            sub: account.roleLabel,
            trailing: RkChip(label: 'Kamu', color: RkColors.goldDark),
          ),
          _Divider(),
          _Row(
            icon: 'user',
            color: Color(partner.accent),
            title: partner.name,
            sub: partner.roleLabel,
          ),
        ]),
        _Group(title: 'PREFERENSI', children: [
          _Row(
            icon: settings.darkMode ? 'sun' : 'moon',
            color: RkColors.gold,
            title: 'Mode Gelap',
            sub: settings.darkMode ? 'Aktif' : 'Nonaktif',
            trailing: Switch(
              value: settings.darkMode,
              activeColor: RkColors.teal,
              onChanged: (v) => store.setDarkMode(v),
            ),
          ),
          _Divider(),
          _Row(
            icon: 'calendar',
            color: RkColors.teal,
            title: 'Tanggal gajian default',
            sub: 'Tanggal ${settings.paydayDefault} tiap bulan',
            onTap: () => _editPayday(context, ref, settings.paydayDefault),
          ),
          _Divider(),
          _Row(
            icon: 'bell',
            color: RkColors.clay,
            title: 'Notifikasi',
            sub: settings.notifEnabled ? 'Aktif' : 'Nonaktif',
            trailing: Switch(
              value: settings.notifEnabled,
              activeColor: RkColors.teal,
              onChanged: (v) => store.setNotif(enabled: v),
            ),
          ),
          _Divider(),
          _Row(
            icon: 'wallet',
            color: RkColors.income,
            title: 'Mata Uang',
            sub: 'Rupiah (IDR)',
          ),
        ]),
        _Group(title: 'DATA & KEAMANAN', children: [
          _Row(
            icon: 'repeat',
            color: RkColors.sage,
            title: 'Reset data contoh',
            sub: 'Kembalikan seluruh data ke bawaan',
            onTap: () => _confirmReset(context, ref),
          ),
        ]),
        _Group(title: 'TENTANG', children: [
          _Row(
            icon: 'home',
            color: RkColors.goldDark,
            title: 'RumahKita',
            sub: 'Rumah yang Hangat, Hati yang Dekat',
            trailing: Text('v$_appVersion',
                style: TextStyle(fontSize: 12, color: p.inkSoft)),
          ),
          _Divider(),
          _Row(
            icon: 'heart',
            color: RkColors.maroon,
            title: 'Bantuan & Masukan',
            onTap: () => rkToast(context, 'Terima kasih 💛'),
          ),
        ]),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () {
            ref.read(activeAccountProvider.notifier).state = null;
          },
          icon: const Icon(Icons.logout, color: RkColors.maroon, size: 18),
          label: const Text('Keluar dari akun',
              style: TextStyle(
                  color: RkColors.maroon, fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: BorderSide(color: RkColors.maroon.withOpacity(0.33)),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(RkRadius.sm)),
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text('RumahKita — dibuat dengan ketenangan.\n© 2026',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: p.inkSoft, height: 1.5)),
        ),
      ],
    );
  }

  void _editPayday(BuildContext context, WidgetRef ref, int current) {
    int val = current;
    showRkSheet(
      context,
      StatefulBuilder(builder: (ctx, setSt) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(title: 'Tanggal Gajian Default'),
            Text(
                'Dipakai bila tak ada transaksi gaji pada bulan tersebut. Periode dimulai pada tanggal ini.',
                style: TextStyle(fontSize: 12, color: ctx.rk.inkSoft)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                    onPressed: () =>
                        setSt(() => val = (val - 1).clamp(1, 28)),
                    icon: const Icon(Icons.remove_circle_outline)),
                Text('$val',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: ctx.rk.ink)),
                IconButton(
                    onPressed: () =>
                        setSt(() => val = (val + 1).clamp(1, 28)),
                    icon: const Icon(Icons.add_circle_outline)),
              ],
            ),
            const SizedBox(height: 16),
            RkButton(
              label: 'Simpan',
              fullWidth: true,
              color: RkColors.teal,
              padding: const EdgeInsets.symmetric(vertical: 14),
              onTap: () {
                ref.read(storeProvider.notifier).setPayday(val);
                Navigator.pop(ctx);
                rkToast(context, 'Tanggal gajian diperbarui');
              },
            ),
            const SizedBox(height: 8),
          ],
        );
      }),
    );
  }

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.rk.card,
        title: Text('Reset data contoh?',
            style: TextStyle(color: ctx.rk.ink)),
        content: Text(
            'Seluruh data akan dikembalikan ke bawaan. Tindakan ini tidak bisa dibatalkan.',
            style: TextStyle(color: ctx.rk.inkSoft)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(storeProvider.notifier).resetToSeed();
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) rkToast(context, 'Data direset ke bawaan');
            },
            child: const Text('Reset',
                style: TextStyle(color: RkColors.maroon)),
          ),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Group({required this.title, required this.children});
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8, left: 4),
          child: Text(title,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: p.inkSoft)),
        ),
        RkCard(
          padding: EdgeInsets.zero,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  final String icon;
  final Color color;
  final String title;
  final String? sub;
  final Widget? trailing;
  final VoidCallback? onTap;
  const _Row({
    required this.icon,
    required this.color,
    required this.title,
    this.sub,
    this.trailing,
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(RkRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(rkIcon(icon), size: 19, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w700, color: p.ink)),
                  if (sub != null)
                    Text(sub!,
                        style: TextStyle(fontSize: 12, color: p.inkSoft)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, indent: 64, color: context.rk.line);
  }
}
