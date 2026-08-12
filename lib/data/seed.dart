import '../models/finance.dart';
import '../models/schedule.dart';
import '../models/together.dart';
import '../models/travel.dart';
import '../theme/tokens.dart';

/// Data awal (dummy) — dipetakan dari seed* di sumber asli.
/// Bulan pada DateTime Dart 1-indeks (Januari=1), sedangkan JS 0-indeks;
/// nilai di sini SUDAH dikonversi (mis. JS bulan 6 => Juli => Dart 7).

const _teal = RkColors.teal;
const _maroon = RkColors.maroon;
const _sage = RkColors.sage;
const _clay = RkColors.clay;
const _gold = RkColors.gold;
const _goldDark = RkColors.goldDark;
const _income = RkColors.income;
const _expense = RkColors.expense;

int c(int argb) => argb;

List<TxCategory> seedCategories() => [
      TxCategory(id: 'makan', name: 'Makan', type: TxType.expense, icon: 'restaurant', color: _clay.value, countsAsDaily: true, limit: 2500000),
      TxCategory(id: 'dapur', name: 'Belanja Dapur', type: TxType.expense, icon: 'cart', color: _sage.value, countsAsDaily: true, limit: 0),
      TxCategory(id: 'hiburan', name: 'Hiburan', type: TxType.expense, icon: 'movie', color: _maroon.value, countsAsDaily: true, limit: 300000),
      TxCategory(id: 'transport', name: 'Transportasi', type: TxType.expense, icon: 'car', color: _teal.value, countsAsDaily: false, limit: 600000),
      TxCategory(id: 'tagihan', name: 'Rumah & Tagihan', type: TxType.expense, icon: 'home', color: _goldDark.value, countsAsDaily: false, limit: 800000),
      TxCategory(id: 'listrik', name: 'Listrik & Air', type: TxType.expense, icon: 'bolt', color: _clay.value, countsAsDaily: false, limit: 0),
      TxCategory(id: 'belanja', name: 'Belanja', type: TxType.expense, icon: 'bag', color: _sage.value, countsAsDaily: false, limit: 500000),
      TxCategory(id: 'gaji', name: 'Gaji', type: TxType.income, icon: 'wallet', color: _income.value, countsAsDaily: false, limit: 0),
      TxCategory(id: 'bonus', name: 'Bonus & Lainnya', type: TxType.income, icon: 'gift', color: _sage.value, countsAsDaily: false, limit: 0),
    ];

// Helper: J(n) = Juli 2026 (Dart bulan 7); Jn(n) = Juni 2026 (bulan 6)
DateTime _j(int d) => DateTime(2026, 7, d);
DateTime _jn(int d) => DateTime(2026, 6, d);

List<Tx> seedTransactions() => [
      Tx(id: 't4', categoryId: 'gaji', amount: 6700000, date: _j(29), note: 'Gaji Juli', by: 'azwar'),
      Tx(id: 't1', categoryId: 'makan', amount: 45000, date: _j(29), note: 'Warteg siang', by: 'azwar'),
      Tx(id: 't2', categoryId: 'hiburan', amount: 28000, date: _j(17), note: 'Kopi + jajan', by: 'dewi'),
      Tx(id: 't3', categoryId: 'dapur', amount: 185000, date: _j(17), note: 'Belanja bulanan', by: 'dewi'),
      Tx(id: 't5', categoryId: 'dapur', amount: 62000, date: _j(16), note: 'Sayur pasar', by: 'dewi'),
      Tx(id: 't6', categoryId: 'transport', amount: 90000, date: _j(15), note: 'Bensin', by: 'azwar'),
      Tx(id: 't7', categoryId: 'makan', amount: 88000, date: _j(15), note: 'Makan malam', by: 'azwar'),
      Tx(id: 't8', categoryId: 'tagihan', amount: 450000, date: _j(14), note: 'Internet + air', by: 'azwar'),
      Tx(id: 't9', categoryId: 'hiburan', amount: 27000, date: _j(13), note: 'Langganan musik', by: 'dewi'),
      Tx(id: 't10', categoryId: 'bonus', amount: 500000, date: _j(2), note: 'THR kecil', by: 'azwar'),
      Tx(id: 't11', categoryId: 'gaji', amount: 6700000, date: _jn(28), note: 'Gaji Juni', by: 'azwar'),
      Tx(id: 't12', categoryId: 'makan', amount: 52000, date: _jn(30), note: 'Bakso', by: 'dewi'),
      // Travel (tripId) → dikecualikan dari kalkulasi keuangan
      Tx(id: 'tt1', categoryId: 'transport', amount: 320000, date: DateTime(2026, 8, 15), note: 'Bensin + tol', by: 'azwar', tripId: 'tr1'),
      Tx(id: 'tt2', categoryId: 'makan', amount: 180000, date: DateTime(2026, 8, 15), note: 'Makan siang tepi pantai', by: 'dewi', tripId: 'tr1'),
      Tx(id: 'tt3', categoryId: 'hiburan', amount: 200000, date: DateTime(2026, 8, 16), note: 'Tiket jeep gumuk pasir', by: 'azwar', tripId: 'tr1'),
      Tx(id: 'tt4', categoryId: 'makan', amount: 145000, date: DateTime(2026, 8, 16), note: 'Seafood malam', by: 'dewi', tripId: 'tr1'),
      Tx(id: 'tt5', categoryId: 'belanja', amount: 260000, date: DateTime(2026, 8, 17), note: 'Oleh-oleh keluarga', by: 'dewi', tripId: 'tr1'),
    ];

List<MatrixItem> seedMatrix() => [
      MatrixItem(id: 'm1', title: 'Bayar PBB rumah', amount: 1250000, quadrant: 'up', year: 2026, month: 8, done: true, by: 'azwar'),
      MatrixItem(id: 'm2', title: 'Perbaikan atap bocor', amount: 850000, quadrant: 'up', year: 2026, month: 8, done: true, by: 'azwar'),
      MatrixItem(id: 'm3', title: 'Treadmill', amount: 1500000, quadrant: 'p', year: 2026, month: 8, done: false, by: 'dewi'),
      MatrixItem(id: 'm4', title: 'Kaca Film mobil', amount: 4000000, quadrant: 'p', year: 2026, month: 9, done: false, by: 'azwar'),
      MatrixItem(id: 'm5', title: 'Servis AC berkala', amount: 300000, quadrant: 'u', year: 2026, month: 8, done: false, by: 'dewi'),
      MatrixItem(id: 'm6', title: 'Perpanjang STNK motor', amount: 350000, quadrant: 'u', year: 2026, month: 9, done: false, by: 'azwar'),
      MatrixItem(id: 'm7', title: 'Ganti gorden kamar', amount: 600000, quadrant: 'n', year: 2026, month: 11, done: false, by: 'dewi'),
      MatrixItem(id: 'm8', title: 'Rak buku anak', amount: 450000, quadrant: 'n', year: 2026, month: 12, done: false, by: 'dewi'),
      MatrixItem(id: 'm_tr1', title: '🎒 Pantai Parangtritis', amount: 1200000, quadrant: 'n', year: 2026, month: 9, done: false, by: 'azwar', sourceType: 'trip', sourceId: 'tr1'),
    ];

const kDefaultBudget = 4000000;
Map<String, int> seedBudget() => {'2026-07': kDefaultBudget, '2026-08': kDefaultBudget};

List<Goal> seedGoals() => [
      Goal(id: 'g1', title: 'Dana Darurat', target: 30000000, saved: 18500000, deadline: DateTime(2026, 12, 31)),
      Goal(id: 'g2', title: 'Liburan Keluarga', target: 8000000, saved: 6400000, deadline: DateTime(2026, 9, 30)),
      Goal(id: 'g3', title: 'Ganti Motor', target: 20000000, saved: 4200000, deadline: DateTime(2027, 6, 30)),
    ];

List<EventCat> seedEventCats() => [
      EventCat(id: 'k1', label: 'Acara', color: _teal.value),
      EventCat(id: 'k2', label: 'Tagihan', color: _expense.value),
      EventCat(id: 'k3', label: 'Ulang Tahun', color: _gold.value),
      EventCat(id: 'k4', label: 'Lainnya', color: _sage.value),
    ];

List<EventItem> seedEvents() => [
      EventItem(id: 'e1', title: 'Bayar listrik', date: DateTime(2026, 7, 30), categoryId: 'k2', note: 'PLN token', recur: Recur(aktif: true, n: 1, unit: 'bulan'), by: 'azwar'),
      EventItem(id: 'e2', title: 'Ulang tahun Istri', date: DateTime(2026, 8, 4), categoryId: 'k3', recur: Recur(aktif: true, n: 1, unit: 'tahun'), by: 'azwar'),
      EventItem(id: 'e3', title: 'Arisan keluarga', date: DateTime(2026, 7, 28), time: const Hm(19, 0), categoryId: 'k1', note: 'Rumah Bude', biaya: 200000, by: 'dewi'),
      EventItem(id: 'e4', title: 'Kontrol dokter', date: DateTime(2026, 8, 12), time: const Hm(10, 0), categoryId: 'k1', by: 'dewi'),
    ];

List<Maintenance> seedMaint() => [
      Maintenance(id: 'm1', name: 'Servis AC', intervalN: 3, intervalUnit: 'bulan', last: DateTime(2026, 5, 10), biaya: 350000, by: 'azwar'),
      Maintenance(id: 'm2', name: 'Ganti filter air', intervalN: 1, intervalUnit: 'bulan', last: DateTime(2026, 6, 25), biaya: 0, by: 'dewi'),
      Maintenance(id: 'm3', name: 'Servis motor', intervalN: 2, intervalUnit: 'bulan', last: DateTime(2026, 7, 20), biaya: 120000, by: 'azwar'),
    ];

List<JournalEntry> seedJournal() => [
      JournalEntry(id: 'j1', date: DateTime(2026, 7, 28), mood: 4, title: 'Arisan yang hangat', body: 'Malam ini kumpul keluarga di rumah Bude. Anak-anak main bersama sepupunya, kami pulang larut tapi hati penuh.', by: 'dewi', gratitude: 'Keluarga besar yang selalu ada'),
      JournalEntry(id: 'j2', date: DateTime(2026, 7, 26), mood: 3, title: 'Hari yang biasa', body: 'Kerjaan menumpuk, tapi sempat ngopi bareng pasangan sore tadi. Cukup untuk menenangkan.', by: 'azwar', gratitude: 'Kopi sore berdua'),
      JournalEntry(id: 'j3', date: DateTime(2026, 7, 24), mood: 5, title: 'Piknik dadakan', body: 'Weekend kami bawa anak ke taman kota. Cuaca cerah, semua tertawa lepas.', by: 'dewi', gratitude: 'Tawa anak-anak'),
    ];

List<Reflection> seedReflections() => [
      Reflection(id: 'r1', date: DateTime(2026, 7, 29), prompt: 'Apa satu hal kecil dari pasanganmu minggu ini yang membuatmu bersyukur?', aAzwar: 'Pasangan menyiapkan bekal favoritku tanpa diminta.', aDewi: '', revealed: false),
      Reflection(id: 'r2', date: DateTime(2026, 7, 22), prompt: 'Kalau kita punya satu hari bebas bersama, kamu ingin melakukan apa?', aAzwar: 'Nonton film seharian dan masak bareng.', aDewi: 'Jalan pagi lalu sarapan di tempat baru.', revealed: true),
    ];

// Bank pertanyaan & kartu percakapan
const reflectionBank = [
  'Apa satu hal yang ingin kamu lakukan bersama sebelum akhir tahun?',
  'Kapan terakhir kali kamu merasa sangat dimengerti olehku?',
  'Hal kecil apa yang bisa kulakukan untuk meringankan harimu?',
  'Kenangan pertama kita yang paling berkesan untukmu?',
  'Apa yang paling kamu syukuri dari rumah tangga kita saat ini?',
  'Satu mimpi untuk keluarga kita 5 tahun ke depan?',
  'Apa cara favoritmu menghabiskan waktu berdua?',
  'Adakah hal yang ingin kamu bicarakan tapi belum sempat?',
  'Apa yang membuatmu merasa paling dekat denganku?',
  'Bagaimana aku bisa jadi pasangan yang lebih baik untukmu?',
];

// Traveling
const tripTemplates = <String, List<String>>{
  'Pantai': ['Baju renang', 'Sunblock', 'Kacamata hitam', 'Sandal', 'Handuk', 'Topi', 'Kamera', 'Obat pribadi'],
  'Gunung': ['Jaket tebal', 'Sepatu hiking', 'Senter', 'Jas hujan', 'Sarung tangan', 'Air minum', 'P3K', 'Powerbank'],
  'Kota': ['Baju ganti', 'Charger HP', 'Dompet & KTP', 'Payung', 'Camilan', 'Buku/hiburan', 'Obat pribadi'],
  'Umum': ['Pakaian ganti', 'Peralatan mandi', 'Charger', 'Dokumen (KTP/tiket)', 'Obat pribadi', 'Uang tunai'],
};

DateTime _d(int y, int m, int day) => DateTime(y, m, day);

List<Trip> seedTrips() => [
      Trip(
        id: 'tr1',
        dest: 'Pantai Parangtritis',
        note: 'Liburan keluarga akhir pekan',
        start: _d(2026, 8, 15),
        end: _d(2026, 8, 17),
        by: 'azwar',
        matrixId: 'm_tr1',
        segments: [
          Segment(id: 'sg1', date: _d(2026, 8, 15), startTime: const Hm(8, 0), mode: 'until', endTime: const Hm(12, 0), location: 'Perjalanan Jogja → Pantai', transport: 'mobil', activity: 'Berangkat & check-in penginapan', estItems: [EstItem(id: 'e1', categoryId: 'transport', amount: 350000)], prep: [PrepItem(id: 'i1', text: 'Bekal perjalanan', done: true), PrepItem(id: 'i2', text: 'Dokumen (KTP & booking)', done: true)]),
          Segment(id: 'sg2', date: _d(2026, 8, 15), startTime: const Hm(15, 0), mode: 'duration', durationMin: 180, location: 'Bibir Pantai Parangtritis', transport: 'jalan', activity: 'Main pasir & foto sunset', estItems: [EstItem(id: 'e2', categoryId: 'makan', amount: 150000)], prep: [PrepItem(id: 'i3', text: 'Sunblock', done: true), PrepItem(id: 'i4', text: 'Kamera'), PrepItem(id: 'i5', text: 'Baju ganti')]),
          Segment(id: 'sg3', date: _d(2026, 8, 16), startTime: const Hm(9, 0), mode: 'until', endTime: const Hm(13, 0), location: 'Gumuk Pasir', transport: 'mobil', activity: 'Sandboarding & naik jeep', estItems: [EstItem(id: 'e3', categoryId: 'hiburan', amount: 400000)], prep: [PrepItem(id: 'i6', text: 'Kacamata hitam'), PrepItem(id: 'i7', text: 'Topi')]),
          Segment(id: 'sg4', date: _d(2026, 8, 17), startTime: const Hm(10, 0), mode: 'until', endTime: const Hm(14, 0), location: 'Pasar oleh-oleh → pulang', transport: 'mobil', activity: 'Beli oleh-oleh & perjalanan pulang', estItems: [EstItem(id: 'e4', categoryId: 'belanja', amount: 300000)], prep: [PrepItem(id: 'i8', text: 'Uang tunai', done: true)]),
        ],
      ),
      Trip(
        id: 'tr3',
        dest: 'Bromo Sunrise',
        note: 'Trip singkat akhir pekan',
        start: _d(2026, 10, 11),
        end: _d(2026, 10, 12),
        by: 'azwar',
        segments: [
          Segment(id: 's31', date: _d(2026, 10, 11), startTime: const Hm(22, 0), mode: 'until', endTime: const Hm(23, 59), location: 'Rumah → basecamp Cemoro Lawang', transport: 'mobil', activity: 'Perjalanan malam menuju Bromo', estItems: [EstItem(id: 'e31a', categoryId: 'transport', amount: 300000)], prep: [PrepItem(id: 'p31a', text: 'Jaket gunung'), PrepItem(id: 'p31b', text: 'Sarung tangan & kupluk'), PrepItem(id: 'p31c', text: 'Senter / headlamp')]),
          Segment(id: 's32', date: _d(2026, 10, 12), startTime: const Hm(3, 30), mode: 'until', endTime: const Hm(6, 30), location: 'Penanjakan 1', transport: 'mobil', activity: 'Sewa jeep & berburu sunrise', estItems: [EstItem(id: 'e32a', categoryId: 'hiburan', amount: 600000), EstItem(id: 'e32b', categoryId: 'makan', amount: 80000)], prep: [PrepItem(id: 'p32a', text: 'Kamera'), PrepItem(id: 'p32b', text: 'Air & cemilan hangat', done: true)]),
          Segment(id: 's33', date: _d(2026, 10, 12), startTime: const Hm(7, 0), mode: 'duration', durationMin: 120, location: 'Lautan Pasir & Kawah Bromo', transport: 'jalan', activity: 'Naik ke kawah & foto lautan pasir', estItems: [EstItem(id: 'e33a', categoryId: 'hiburan', amount: 100000)], prep: [PrepItem(id: 'p33a', text: 'Masker debu'), PrepItem(id: 'p33b', text: 'Sepatu tertutup')]),
          Segment(id: 's34', date: _d(2026, 10, 12), startTime: const Hm(11, 0), mode: 'until', endTime: const Hm(16, 0), location: 'Bromo → rumah', transport: 'mobil', activity: 'Perjalanan pulang & makan siang di jalan', estItems: [EstItem(id: 'e34a', categoryId: 'transport', amount: 300000), EstItem(id: 'e34b', categoryId: 'makan', amount: 120000)], prep: [PrepItem(id: 'p34a', text: 'Isi bensin')]),
        ],
      ),
    ];
