import '../theme/tokens.dart';

/// Definisi akun keluarga (dari ACCOUNTS di sumber asli).
class Account {
  final String key;
  final String name;
  final String roleLabel;
  final int accent; // ARGB
  final String email;
  const Account(this.key, this.name, this.roleLabel, this.accent, this.email);
}

const kAccounts = <Account>[
  Account('azwar', 'Azwar', 'Suami', 0xFF3E6B63, 'azwar@rumahkita.app'),
  Account('dewi', 'Dewi', 'Istri', 0xFF8C4A4A, 'dewi@rumahkita.app'),
];

Account accountByKey(String k) =>
    kAccounts.firstWhere((a) => a.key == k, orElse: () => kAccounts.first);

/// Pengaturan aplikasi (disimpan sebagai satu objek di Hive box 'meta').
class AppSettings {
  int paydayDefault;
  // periodOverrides: key "YYYY-MM" -> {start:"y-m-d", end:"y-m-d"}
  Map<String, Map<String, String>> periodOverrides;
  // budgetLimits: key "YYYY-MM" -> nominal
  Map<String, int> budgetLimits;
  bool notifEnabled;
  bool notifEvents;
  bool notifMaintenance;
  String homeLocation;
  int lockSec;
  bool darkMode;

  AppSettings({
    this.paydayDefault = 28,
    Map<String, Map<String, String>>? periodOverrides,
    Map<String, int>? budgetLimits,
    this.notifEnabled = false,
    this.notifEvents = true,
    this.notifMaintenance = true,
    this.homeLocation = '',
    this.lockSec = 60,
    this.darkMode = false,
  })  : periodOverrides = periodOverrides ?? {},
        budgetLimits = budgetLimits ?? {};

  Map<String, dynamic> toMap() => {
        'paydayDefault': paydayDefault,
        'periodOverrides': periodOverrides,
        'budgetLimits': budgetLimits,
        'notifEnabled': notifEnabled,
        'notifEvents': notifEvents,
        'notifMaintenance': notifMaintenance,
        'homeLocation': homeLocation,
        'lockSec': lockSec,
        'darkMode': darkMode,
      };

  static AppSettings fromMap(Map m) {
    Map<String, Map<String, String>> po = {};
    final rawPo = m['periodOverrides'];
    if (rawPo is Map) {
      rawPo.forEach((k, v) {
        if (v is Map) {
          po[k.toString()] =
              v.map((kk, vv) => MapEntry(kk.toString(), vv.toString()));
        }
      });
    }
    Map<String, int> bl = {};
    final rawBl = m['budgetLimits'];
    if (rawBl is Map) {
      rawBl.forEach((k, v) => bl[k.toString()] = (v as num).toInt());
    }
    return AppSettings(
      paydayDefault: (m['paydayDefault'] ?? 28) as int,
      periodOverrides: po,
      budgetLimits: bl,
      notifEnabled: (m['notifEnabled'] ?? false) as bool,
      notifEvents: (m['notifEvents'] ?? true) as bool,
      notifMaintenance: (m['notifMaintenance'] ?? true) as bool,
      homeLocation: (m['homeLocation'] ?? '') as String,
      lockSec: (m['lockSec'] ?? 60) as int,
      darkMode: (m['darkMode'] ?? false) as bool,
    );
  }
}

/// Label kuadran matrix (dipakai UI).
class QuadInfo {
  final String label;
  final int color;
  const QuadInfo(this.label, this.color);
}

const kQuad = <String, QuadInfo>{
  'up': QuadInfo('Urgent & Penting', 0xFFB5544E),
  'p': QuadInfo('Penting', 0xFF3E6B63),
  'u': QuadInfo('Urgent', 0xFFB5713F),
  'n': QuadInfo('Nanti Saja', 0xFF7E8C6A),
};

/// Emoji & label mood (dari MOODS / MOOD_LABELS).
const kMoods = ['😴', '😔', '😐', '🙂', '😄', '🥰'];
const kMoodLabels = [
  'Lelah',
  'Sedih',
  'Biasa',
  'Tenang',
  'Senang',
  'Penuh cinta'
];
