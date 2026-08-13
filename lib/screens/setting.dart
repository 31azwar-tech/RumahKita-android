import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/store.dart';
import '../logic/backup.dart';
import '../models/settings.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/icons.dart';
import 'changelog.dart';
import 'goals.dart' show OverlayHeader;

const _appVersion = '1.0';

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
                    Text('${account.roleLabel} · Keluarga Azwar & Dewi',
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
            trailing: Icon(Icons.chevron_right, color: p.inkSoft),
            onTap: () => rkToast(context, 'Beralih akun dari layar kunci.'),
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
            icon: 'bell',
            color: RkColors.clay,
            title: 'Notifikasi',
            sub: 'Pengingat acara & jatuh tempo',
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
          _Divider(),
          _Row(
            icon: 'calendar',
            color: RkColors.teal,
            title: 'Atur periode manual',
            sub: 'Tanggal gajian default: tanggal ${settings.paydayDefault}',
            trailing: Icon(Icons.chevron_right, color: p.inkSoft),
            onTap: () => _editPayday(context, ref, settings.paydayDefault),
          ),
        ]),
        _Group(title: 'DATA & KEAMANAN', children: [
          _Row(
            icon: 'bell',
            color: RkColors.teal,
            title: 'Keamanan & kunci',
            sub: 'Durasi kunci layar otomatis',
            trailing: Icon(Icons.chevron_right, color: p.inkSoft),
            onTap: () => _lockSheet(context, ref, settings.lockSec),
          ),
          _Divider(),
          _Row(
            icon: 'user',
            color: RkColors.clay,
            title: 'Ubah kata sandi',
            sub: 'Kelola PIN & kata sandi akun',
            trailing: Icon(Icons.chevron_right, color: p.inkSoft),
            onTap: () =>
                rkToast(context, 'Kelola kata sandi dari layar kunci.'),
          ),
          _Divider(),
          _Row(
            icon: 'repeat',
            color: RkColors.sage,
            title: 'Log Aktivitas',
            sub: 'Riwayat pencatatan data',
            trailing: Icon(Icons.chevron_right, color: p.inkSoft),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const _ActivityScreen())),
          ),
          _Divider(),
          _Row(
            icon: 'trending',
            color: RkColors.goldDark,
            title: 'Export data (JSON)',
            sub: 'Unduh cadangan seluruh data',
            trailing: Icon(Icons.chevron_right, color: p.inkSoft),
            onTap: () async {
              rkToast(context, 'Menyiapkan cadangan…');
              try {
                await exportBackupJson(ref.read(storeProvider));
              } catch (_) {
                if (context.mounted) {
                  rkToast(context, 'Gagal menyiapkan cadangan.');
                }
              }
            },
          ),
          _Divider(),
          _Row(
            icon: 'repeat',
            color: RkColors.maroon,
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
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('v$_appVersion',
                    style: TextStyle(fontSize: 12, color: p.inkSoft)),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: p.inkSoft),
              ],
            ),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const ChangelogScreen())),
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
          child: Text('© 2026 Keluarga Azwar & Dewi',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: p.inkSoft, height: 1.5)),
        ),
      ],
    );
  }

  void _lockSheet(BuildContext context, WidgetRef ref, int current) {
    const opts = <(int, String)>[
      (0, 'Nonaktif'),
      (30, '30 detik'),
      (60, '1 menit'),
      (300, '5 menit'),
    ];
    showRkSheet(
      context,
      StatefulBuilder(builder: (ctx, setSt) {
        var val = current;
        return StatefulBuilder(builder: (ctx2, setSt2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SheetHeader(title: 'Keamanan & Kunci'),
              Text('Kunci layar otomatis setelah aplikasi tak aktif.',
                  style: TextStyle(fontSize: 12, color: ctx2.rk.inkSoft)),
              const SizedBox(height: 14),
              for (final o in opts)
                InkWell(
                  onTap: () => setSt2(() => val = o.$1),
                  borderRadius: BorderRadius.circular(RkRadius.sm),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                            val == o.$1
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            color: val == o.$1
                                ? RkColors.teal
                                : ctx2.rk.inkSoft,
                            size: 22),
                        const SizedBox(width: 12),
                        Text(o.$2,
                            style: TextStyle(
                                fontSize: 15, color: ctx2.rk.ink)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              RkButton(
                label: 'Simpan',
                fullWidth: true,
                color: RkColors.teal,
                padding: const EdgeInsets.symmetric(vertical: 14),
                onTap: () {
                  ref.read(storeProvider.notifier).setLockSec(val);
                  Navigator.pop(ctx2);
                  rkToast(context, 'Pengaturan kunci disimpan');
                },
              ),
              const SizedBox(height: 8),
            ],
          );
        });
      }),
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
            const SheetHeader(title: 'Atur Periode Manual'),
            Text(
                'Tanggal gajian menandai awal periode. Dipakai bila tak ada transaksi gaji pada bulan tersebut.',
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
                rkToast(context, 'Periode diperbarui');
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

/// Log Aktivitas — riwayat pencatatan (dari transaksi terbaru).
class _ActivityScreen extends ConsumerWidget {
  const _ActivityScreen();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.rk;
    final s = ref.watch(storeProvider);
    final txs = [...s.transactions]..sort((a, b) => b.date.compareTo(a.date));
    final calc = s.calc;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            const OverlayHeader(title: 'Log Aktivitas'),
            Expanded(
              child: txs.isEmpty
                  ? Center(
                      child: Text('Belum ada aktivitas.',
                          style: TextStyle(color: p.inkSoft)))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
                      itemCount: txs.length > 60 ? 60 : txs.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, color: p.line),
                      itemBuilder: (ctx, i) {
                        final t = txs[i];
                        final cat = calc.catById(t.categoryId);
                        final inc = calc.isIncome(t);
                        final acc = accountByKey(t.by);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: (inc
                                          ? RkColors.income
                                          : RkColors.expense)
                                      .withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                    inc
                                        ? Icons.south_west
                                        : Icons.north_east,
                                    size: 17,
                                    color: inc
                                        ? RkColors.income
                                        : RkColors.expense),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        t.note.isEmpty
                                            ? (cat?.name ?? 'Transaksi')
                                            : t.note,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: p.ink)),
                                    Text(
                                        '${cat?.name ?? '-'} · ${tanggal(t.date)} · ${acc.name}',
                                        style: TextStyle(
                                            fontSize: 12, color: p.inkSoft)),
                                  ],
                                ),
                              ),
                              Text('${inc ? '+' : '−'}${rupiah(t.amount)}',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: inc
                                          ? RkColors.income
                                          : RkColors.expense)),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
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
