import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/common.dart';
import '../widgets/glyphs.dart';
import 'goals.dart' show OverlayHeader;

/// Catatan Perubahan (Changelog) — v1.0.
class ChangelogScreen extends StatelessWidget {
  const ChangelogScreen({super.key});

  static const _v10 = <String>[
    'Rilis perdana RumahKita — Rumah yang Hangat, Hati yang Dekat: super-app keluarga yang menyatukan keuangan & kebersamaan dalam satu aplikasi.',
    'Keuangan — catat pemasukan/pengeluaran, kategori, Anggaran per periode gajian (status Aman/Over), Laporan ringkas, dan Goal menabung.',
    'Budget Matrix (Eisenhower) — rencana belanja terurut Penting/Mendesak; item berbiaya otomatis terhubung ke anggaran; ada budget bulanan terpisah & riwayat plan.',
    'Kalender & Pengingat — acara, perawatan berkala, dan jatuh tempo tagihan; notifikasi perangkat; item berbiaya otomatis masuk perencanaan.',
    'Kebersamaan — Jurnal Keluarga (dengan mood & rasa syukur), sesi Berdua/Refleksi, dan Kartu Percakapan untuk merawat hubungan.',
    'Traveling — Persiapan (checklist) + Rencana harian (agenda per hari); biaya aktual per trip lewat penandaan transaksi Travel.',
    'AI Asisten — tanya-jawab keuangan & jadwal langsung dari data, membedakan tagihan vs pengeluaran, bekerja offline.',
    'Dua akun keluarga (Suami & Istri) dengan tema terang/gelap dan identitas masing-masing; Log Aktivitas riwayat tambah/ubah/hapus.',
    'Keamanan & kenyamanan — kunci layar dengan PIN numerik (durasi bisa diatur), tampil/sembunyi kata sandi, dan tetap masuk saat pindah aplikasi.',
    'Ekspor & cadangan — Anggaran & Rencana ke PDF, JPG, dan Excel; unduh cadangan data (JSON).',
    'Pengalaman aplikasi — bisa dipasang seperti aplikasi (PWA), sinkronisasi real-time dua perangkat, dan antarmuka yang tenang & elegan.',
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.rk;
    return Scaffold(
      backgroundColor: p.bg,
      body: SafeArea(
        child: Column(
          children: [
            const OverlayHeader(title: 'Catatan Perubahan'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 40),
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: RkColors.gold.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: const Icon(Icons.home_outlined,
                            color: RkColors.goldDark, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('RumahKita',
                              style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                  color: p.ink)),
                          Text('Versi 1.0 · Android',
                              style:
                                  TextStyle(fontSize: 12, color: p.inkSoft)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  RkCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            RkChip(label: 'v1.0', color: RkColors.goldDark),
                            const SizedBox(width: 8),
                            RkChip(label: 'Terbaru', color: RkColors.teal),
                          ],
                        ),
                        const SizedBox(height: 14),
                        for (final line in _v10)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  margin: const EdgeInsets.only(top: 7, right: 10),
                                  decoration: const BoxDecoration(
                                    color: RkColors.gold,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                Expanded(
                                  child: Text(line,
                                      style: TextStyle(
                                          fontSize: 13.5,
                                          height: 1.5,
                                          color: p.ink)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Column(
                      children: [
                        const RkCoinGlyph(size: 22, color: RkColors.sage),
                        const SizedBox(height: 6),
                        Text('RumahKita — Anchor of Serenity',
                            style: TextStyle(fontSize: 11, color: p.inkSoft)),
                      ],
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
