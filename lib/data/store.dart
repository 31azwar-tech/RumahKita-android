import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

import '../models/finance.dart';
import '../models/schedule.dart';
import '../models/together.dart';
import '../models/travel.dart';
import '../models/settings.dart';
import '../logic/finance_logic.dart';
import 'seed.dart';

const _uuid = Uuid();
String newId(String prefix) => '$prefix${_uuid.v4().substring(0, 8)}';

/// Nama-nama Hive box.
class Boxes {
  static const categories = 'categories';
  static const transactions = 'transactions';
  static const matrix = 'matrix';
  static const budget = 'budget'; // Map<String,int> disimpan di meta
  static const goals = 'goals';
  static const eventCats = 'eventCats';
  static const events = 'events';
  static const maintenance = 'maintenance';
  static const journal = 'journal';
  static const reflections = 'reflections';
  static const trips = 'trips';
  static const meta = 'meta'; // settings, monthlyBudget, activeAccount, flags
}

/// Snapshot immutable dari seluruh state, dipakai oleh UI.
@immutable
class AppState {
  final List<TxCategory> categories;
  final List<Tx> transactions;
  final List<MatrixItem> matrix;
  final Map<String, int> monthlyBudget;
  final List<Goal> goals;
  final List<EventCat> eventCats;
  final List<EventItem> events;
  final List<Maintenance> maintenance;
  final List<JournalEntry> journal;
  final List<Reflection> reflections;
  final List<Trip> trips;
  final AppSettings settings;

  const AppState({
    required this.categories,
    required this.transactions,
    required this.matrix,
    required this.monthlyBudget,
    required this.goals,
    required this.eventCats,
    required this.events,
    required this.maintenance,
    required this.journal,
    required this.reflections,
    required this.trips,
    required this.settings,
  });

  AppState copyWith({
    List<TxCategory>? categories,
    List<Tx>? transactions,
    List<MatrixItem>? matrix,
    Map<String, int>? monthlyBudget,
    List<Goal>? goals,
    List<EventCat>? eventCats,
    List<EventItem>? events,
    List<Maintenance>? maintenance,
    List<JournalEntry>? journal,
    List<Reflection>? reflections,
    List<Trip>? trips,
    AppSettings? settings,
  }) =>
      AppState(
        categories: categories ?? this.categories,
        transactions: transactions ?? this.transactions,
        matrix: matrix ?? this.matrix,
        monthlyBudget: monthlyBudget ?? this.monthlyBudget,
        goals: goals ?? this.goals,
        eventCats: eventCats ?? this.eventCats,
        events: events ?? this.events,
        maintenance: maintenance ?? this.maintenance,
        journal: journal ?? this.journal,
        reflections: reflections ?? this.reflections,
        trips: trips ?? this.trips,
        settings: settings ?? this.settings,
      );

  /// Kalkulator keuangan turunan dari state saat ini.
  FinanceLogic get calc => FinanceLogic(
        transactions: transactions,
        categories: categories,
        settings: settings,
      );
}

/// Versi data seed. Naikkan bila seed diubah agar box lama di-reset.
const kSeedVersion = 'v1';

class StoreNotifier extends StateNotifier<AppState> {
  StoreNotifier(super.state);

  // ---- Boxes ----
  Box<TxCategory> get _bCat => Hive.box<TxCategory>(Boxes.categories);
  Box<Tx> get _bTx => Hive.box<Tx>(Boxes.transactions);
  Box<MatrixItem> get _bMatrix => Hive.box<MatrixItem>(Boxes.matrix);
  Box<Goal> get _bGoal => Hive.box<Goal>(Boxes.goals);
  Box<EventCat> get _bEventCat => Hive.box<EventCat>(Boxes.eventCats);
  Box<EventItem> get _bEvent => Hive.box<EventItem>(Boxes.events);
  Box<Maintenance> get _bMaint => Hive.box<Maintenance>(Boxes.maintenance);
  Box<JournalEntry> get _bJournal => Hive.box<JournalEntry>(Boxes.journal);
  Box<Reflection> get _bRef => Hive.box<Reflection>(Boxes.reflections);
  Box<Trip> get _bTrip => Hive.box<Trip>(Boxes.trips);
  Box get _bMeta => Hive.box(Boxes.meta);

  void _saveMeta() {
    _bMeta.put('settings', state.settings.toMap());
    _bMeta.put('monthlyBudget', state.monthlyBudget);
  }

  // ================= FINANCE =================
  void addTx(Tx t) {
    _bTx.put(t.id, t);
    state = state.copyWith(transactions: [..._bTx.values]);
  }

  void updateTx(Tx t) {
    _bTx.put(t.id, t);
    state = state.copyWith(transactions: [..._bTx.values]);
  }

  void deleteTx(String id) {
    _bTx.delete(id);
    state = state.copyWith(transactions: [..._bTx.values]);
  }

  void addCategory(TxCategory c) {
    _bCat.put(c.id, c);
    state = state.copyWith(categories: [..._bCat.values]);
  }

  void updateCategory(TxCategory c) {
    _bCat.put(c.id, c);
    state = state.copyWith(categories: [..._bCat.values]);
  }

  void deleteCategory(String id) {
    _bCat.delete(id);
    state = state.copyWith(categories: [..._bCat.values]);
  }

  void setBudget(String pkey, int amount) {
    final map = {...state.monthlyBudget, pkey: amount};
    state = state.copyWith(monthlyBudget: map);
    _saveMeta();
  }

  // ---- Matrix ----
  void addMatrix(MatrixItem m) {
    _bMatrix.put(m.id, m);
    state = state.copyWith(matrix: [..._bMatrix.values]);
  }

  void updateMatrix(MatrixItem m) {
    _bMatrix.put(m.id, m);
    state = state.copyWith(matrix: [..._bMatrix.values]);
  }

  void deleteMatrix(String id) {
    _bMatrix.delete(id);
    state = state.copyWith(matrix: [..._bMatrix.values]);
  }

  void toggleMatrixDone(String id) {
    final m = _bMatrix.get(id);
    if (m == null) return;
    m.done = !m.done;
    _bMatrix.put(id, m);
    state = state.copyWith(matrix: [..._bMatrix.values]);
  }

  // ---- Goals ----
  void addGoal(Goal g) {
    _bGoal.put(g.id, g);
    state = state.copyWith(goals: [..._bGoal.values]);
  }

  void updateGoal(Goal g) {
    _bGoal.put(g.id, g);
    state = state.copyWith(goals: [..._bGoal.values]);
  }

  void deleteGoal(String id) {
    _bGoal.delete(id);
    state = state.copyWith(goals: [..._bGoal.values]);
  }

  // ================= SCHEDULE =================
  void addEvent(EventItem e) {
    _bEvent.put(e.id, e);
    state = state.copyWith(events: [..._bEvent.values]);
  }

  void updateEvent(EventItem e) {
    _bEvent.put(e.id, e);
    state = state.copyWith(events: [..._bEvent.values]);
  }

  void deleteEvent(String id) {
    _bEvent.delete(id);
    state = state.copyWith(events: [..._bEvent.values]);
  }

  void toggleEventDone(String id) {
    final e = _bEvent.get(id);
    if (e == null) return;
    e.done = !e.done;
    _bEvent.put(id, e);
    state = state.copyWith(events: [..._bEvent.values]);
  }

  void addMaintenance(Maintenance m) {
    _bMaint.put(m.id, m);
    state = state.copyWith(maintenance: [..._bMaint.values]);
  }

  void updateMaintenance(Maintenance m) {
    _bMaint.put(m.id, m);
    state = state.copyWith(maintenance: [..._bMaint.values]);
  }

  void deleteMaintenance(String id) {
    _bMaint.delete(id);
    state = state.copyWith(maintenance: [..._bMaint.values]);
  }

  /// Tandai maintenance selesai → majukan "last" ke tanggal jatuh tempo.
  void completeMaintenance(String id) {
    final m = _bMaint.get(id);
    if (m == null) return;
    final due = nextDue(m);
    if (due != null) m.last = due;
    _bMaint.put(id, m);
    state = state.copyWith(maintenance: [..._bMaint.values]);
  }

  void addEventCat(EventCat c) {
    _bEventCat.put(c.id, c);
    state = state.copyWith(eventCats: [..._bEventCat.values]);
  }

  void deleteEventCat(String id) {
    _bEventCat.delete(id);
    state = state.copyWith(eventCats: [..._bEventCat.values]);
  }

  // ================= KEBERSAMAAN =================
  void addJournal(JournalEntry j) {
    _bJournal.put(j.id, j);
    state = state.copyWith(journal: [..._bJournal.values]);
  }

  void updateJournal(JournalEntry j) {
    _bJournal.put(j.id, j);
    state = state.copyWith(journal: [..._bJournal.values]);
  }

  void deleteJournal(String id) {
    _bJournal.delete(id);
    state = state.copyWith(journal: [..._bJournal.values]);
  }

  void addReflection(Reflection r) {
    _bRef.put(r.id, r);
    state = state.copyWith(reflections: [..._bRef.values]);
  }

  void updateReflection(Reflection r) {
    _bRef.put(r.id, r);
    state = state.copyWith(reflections: [..._bRef.values]);
  }

  void deleteReflection(String id) {
    _bRef.delete(id);
    state = state.copyWith(reflections: [..._bRef.values]);
  }

  // ================= TRAVEL =================
  void addTrip(Trip t) {
    _bTrip.put(t.id, t);
    state = state.copyWith(trips: [..._bTrip.values]);
  }

  void updateTrip(Trip t) {
    _bTrip.put(t.id, t);
    state = state.copyWith(trips: [..._bTrip.values]);
  }

  void deleteTrip(String id) {
    _bTrip.delete(id);
    state = state.copyWith(trips: [..._bTrip.values]);
  }

  // ================= SETTINGS =================
  void _mutSettings(void Function(AppSettings s) fn) {
    final s = state.settings;
    fn(s);
    state = state.copyWith(settings: s);
    _saveMeta();
  }

  void setPayday(int n) => _mutSettings((s) => s.paydayDefault = n);
  void setDarkMode(bool v) => _mutSettings((s) => s.darkMode = v);
  void setHomeLocation(String v) => _mutSettings((s) => s.homeLocation = v);
  void setLockSec(int v) => _mutSettings((s) => s.lockSec = v);
  void setNotif({bool? enabled, bool? events, bool? maintenance}) =>
      _mutSettings((s) {
        if (enabled != null) s.notifEnabled = enabled;
        if (events != null) s.notifEvents = events;
        if (maintenance != null) s.notifMaintenance = maintenance;
      });

  void setPeriodOverride(String pkey, String start, String end) =>
      _mutSettings((s) => s.periodOverrides[pkey] = {'start': start, 'end': end});
  void clearPeriodOverride(String pkey) =>
      _mutSettings((s) => s.periodOverrides.remove(pkey));
  void setBudgetLimit(String pkey, int amount) => _mutSettings((s) {
        if (amount <= 0) {
          s.budgetLimits.remove(pkey);
        } else {
          s.budgetLimits[pkey] = amount;
        }
      });

  /// Reset semua data ke seed (dipakai di Setting).
  Future<void> resetToSeed() async {
    await _clearAll();
    await _seedAll();
    state = _readAll();
  }

  Future<void> _clearAll() async {
    await _bCat.clear();
    await _bTx.clear();
    await _bMatrix.clear();
    await _bGoal.clear();
    await _bEventCat.clear();
    await _bEvent.clear();
    await _bMaint.clear();
    await _bJournal.clear();
    await _bRef.clear();
    await _bTrip.clear();
  }

  Future<void> _seedAll() async {
    for (final x in seedCategories()) {
      _bCat.put(x.id, x);
    }
    for (final x in seedTransactions()) {
      _bTx.put(x.id, x);
    }
    for (final x in seedMatrix()) {
      _bMatrix.put(x.id, x);
    }
    for (final x in seedGoals()) {
      _bGoal.put(x.id, x);
    }
    for (final x in seedEventCats()) {
      _bEventCat.put(x.id, x);
    }
    for (final x in seedEvents()) {
      _bEvent.put(x.id, x);
    }
    for (final x in seedMaint()) {
      _bMaint.put(x.id, x);
    }
    for (final x in seedJournal()) {
      _bJournal.put(x.id, x);
    }
    for (final x in seedReflections()) {
      _bRef.put(x.id, x);
    }
    for (final x in seedTrips()) {
      _bTrip.put(x.id, x);
    }
    _bMeta.put('monthlyBudget', seedBudget());
    _bMeta.put('settings', AppSettings().toMap());
    _bMeta.put('seedVersion', kSeedVersion);
  }

  AppState _readAll() {
    final rawBudget = _bMeta.get('monthlyBudget', defaultValue: seedBudget());
    final budget = <String, int>{};
    (rawBudget as Map).forEach((k, v) => budget[k.toString()] = (v as num).toInt());
    final rawSettings = _bMeta.get('settings');
    final settings = rawSettings is Map
        ? AppSettings.fromMap(rawSettings)
        : AppSettings();
    return AppState(
      categories: [..._bCat.values],
      transactions: [..._bTx.values],
      matrix: [..._bMatrix.values],
      monthlyBudget: budget,
      goals: [..._bGoal.values],
      eventCats: [..._bEventCat.values],
      events: [..._bEvent.values],
      maintenance: [..._bMaint.values],
      journal: [..._bJournal.values],
      reflections: [..._bRef.values],
      trips: [..._bTrip.values],
      settings: settings,
    );
  }

  /// Dipanggil sekali dari luar untuk inisialisasi awal (setelah box dibuka).
  static Future<AppState> bootstrap() async {
    final meta = Hive.box(Boxes.meta);
    final ver = meta.get('seedVersion');
    final needSeed = ver != kSeedVersion ||
        Hive.box<TxCategory>(Boxes.categories).isEmpty;
    final tmp = StoreNotifier(_empty());
    if (needSeed) {
      await tmp._clearAll();
      await tmp._seedAll();
    }
    return tmp._readAll();
  }

  static AppState _empty() => AppState(
        categories: const [],
        transactions: const [],
        matrix: const [],
        monthlyBudget: const {},
        goals: const [],
        eventCats: const [],
        events: const [],
        maintenance: const [],
        journal: const [],
        reflections: const [],
        trips: const [],
        settings: AppSettings(),
      );
}

/// Provider store — diinisialisasi dari main() setelah bootstrap.
final storeProvider =
    StateNotifierProvider<StoreNotifier, AppState>((ref) {
  return StoreNotifier(StoreNotifier._empty());
});

/// Akun aktif (login) — disimpan di meta box.
final activeAccountProvider =
    StateProvider<Account?>((ref) => null);
