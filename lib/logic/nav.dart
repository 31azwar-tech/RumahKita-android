import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tab utama Shell (0 Beranda, 1 Anggaran, 2 Kalender, 3 Matrix, 4 Setting).
/// Dibuat provider agar bisa dipindah dari Beranda (grid cepat) → tab lain.
final shellTabProvider = StateProvider<int>((ref) => 0);

/// Sub-tab layar Kalender/Jadwal (0 Kalender, 1 Perawatan, 2 Pengingat).
/// Dipakai grid "Maintenance" di Beranda agar langsung membuka tab Perawatan.
final scheduleSubProvider = StateProvider<int>((ref) => 0);
