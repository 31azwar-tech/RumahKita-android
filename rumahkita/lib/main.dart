import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/store.dart';
import 'models/finance.dart';
import 'models/schedule.dart';
import 'models/together.dart';
import 'models/travel.dart';
import 'theme/app_theme.dart';
import 'theme/tokens.dart';
import 'screens/splash.dart';
import 'screens/login.dart';
import 'screens/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  _registerAdapters();
  await _openBoxes();

  final initial = await StoreNotifier.bootstrap();

  runApp(ProviderScope(
    overrides: [
      storeProvider.overrideWith((ref) => StoreNotifier(initial)),
    ],
    child: const RumahKitaApp(),
  ));
}

void _registerAdapters() {
  Hive.registerAdapter(TxCategoryAdapter());
  Hive.registerAdapter(TxAdapter());
  Hive.registerAdapter(MatrixItemAdapter());
  Hive.registerAdapter(GoalAdapter());
  Hive.registerAdapter(EventCatAdapter());
  Hive.registerAdapter(EventItemAdapter());
  Hive.registerAdapter(MaintenanceAdapter());
  Hive.registerAdapter(JournalEntryAdapter());
  Hive.registerAdapter(ReflectionAdapter());
  Hive.registerAdapter(EstItemAdapter());
  Hive.registerAdapter(PrepItemAdapter());
  Hive.registerAdapter(SegmentAdapter());
  Hive.registerAdapter(TripAdapter());
}

Future<void> _openBoxes() async {
  await Hive.openBox<TxCategory>(Boxes.categories);
  await Hive.openBox<Tx>(Boxes.transactions);
  await Hive.openBox<MatrixItem>(Boxes.matrix);
  await Hive.openBox<Goal>(Boxes.goals);
  await Hive.openBox<EventCat>(Boxes.eventCats);
  await Hive.openBox<EventItem>(Boxes.events);
  await Hive.openBox<Maintenance>(Boxes.maintenance);
  await Hive.openBox<JournalEntry>(Boxes.journal);
  await Hive.openBox<Reflection>(Boxes.reflections);
  await Hive.openBox<Trip>(Boxes.trips);
  await Hive.openBox(Boxes.meta);
}

class RumahKitaApp extends ConsumerWidget {
  const RumahKitaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(
        storeProvider.select((s) => s.settings.darkMode));
    final brightness = dark ? Brightness.dark : Brightness.light;
    final palette = dark ? RkPalette.dark : RkPalette.light;

    return MaterialApp(
      title: 'RumahKita',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(brightness),
      home: RkTheme(
        palette: palette,
        child: const _Root(),
      ),
      builder: (context, child) => RkTheme(
        palette: palette,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

/// Root: kelola alur splash → login → shell.
class _Root extends ConsumerStatefulWidget {
  const _Root();
  @override
  ConsumerState<_Root> createState() => _RootState();
}

class _RootState extends ConsumerState<_Root> {
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_splashDone) return const SplashScreen();
    final account = ref.watch(activeAccountProvider);
    if (account == null) return const LoginScreen();
    return const Shell();
  }
}
