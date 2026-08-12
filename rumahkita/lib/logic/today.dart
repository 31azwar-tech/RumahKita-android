/// Referensi "hari ini" — mirror FIN_TODAY di sumber (waktu nyata perangkat).
/// Dipisah agar mudah di-mock saat pengujian.
DateTime finToday() => DateTime.now();

DateTime todayDateOnly() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}
