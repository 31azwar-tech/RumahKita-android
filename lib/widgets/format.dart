import 'dart:math' as math;
import 'package:intl/intl.dart';
import '../logic/finance_logic.dart' show bulan, bulanSg;

final _rp = NumberFormat.decimalPattern('id');

/// Ringkas nominal untuk sumbu grafik: "3,8jt", "250rb", "0".
String shortRp(num n) {
  if (n >= 1e6) {
    final v = n / 1e6;
    final s = v == v.roundToDouble()
        ? v.toStringAsFixed(0)
        : v.toStringAsFixed(1).replaceAll('.', ',');
    return '${s}jt';
  }
  if (n >= 1e3) {
    final v = n / 1e3;
    final s = v == v.roundToDouble()
        ? v.toStringAsFixed(0)
        : v.toStringAsFixed(1).replaceAll('.', ',');
    return '${s}rb';
  }
  return n.round().toString();
}

/// Pembulatan ke atas ke angka "cantik" untuk batas atas sumbu grafik.
int niceCeil(num n) {
  if (n <= 0) return 1;
  final mag = math.pow(10, (math.log(n) / math.ln10).floor()).toDouble();
  final norm = n / mag;
  double nice;
  if (norm <= 1) {
    nice = 1;
  } else if (norm <= 2) {
    nice = 2;
  } else if (norm <= 2.5) {
    nice = 2.5;
  } else if (norm <= 5) {
    nice = 5;
  } else {
    nice = 10;
  }
  return (nice * mag).ceil();
}

/// "Rp 1.250.000"
String rupiah(num n) => 'Rp ${_rp.format(n.round())}';

/// "1.250.000" tanpa prefiks
String angka(num n) => _rp.format(n.round());

/// "17 Jul 2026"
String tanggal(DateTime d) => '${d.day} ${bulanSg[d.month - 1]} ${d.year}';

/// "17 Juli 2026"
String tanggalPanjang(DateTime d) => '${d.day} ${bulan[d.month - 1]} ${d.year}';

/// "Sen, 17 Jul"
String tanggalHari(DateTime d) {
  const hari = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
  return '${hari[d.weekday - 1]}, ${d.day} ${bulanSg[d.month - 1]}';
}

/// "08:30"
String jam(int h, int m) =>
    '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

String toInputDate(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
