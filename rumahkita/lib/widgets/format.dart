import 'package:intl/intl.dart';
import '../logic/finance_logic.dart' show bulan, bulanSg;

final _rp = NumberFormat.decimalPattern('id');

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
